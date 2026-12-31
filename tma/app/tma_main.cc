// Owner: Time And Time Studio
// Date: 2026-10-09 08:50 +0700

#include <cstdio>
#include <span>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "content/public/app/content_main.h"
#include "tma/app/tma_main_delegate.h"
#include "tma/app/tma_single_instance.h"

namespace {

using Args = std::span<const char* const>;

// Chromium launches every helper -- renderer, GPU, zygote, utility -- off this
// same binary and names it on the command line with --type=<kind>. That is the
// one thing a process may legitimately carry, so a command line without it is
// the browser process, and therefore the only one a human can have started.
bool LaunchedByChromium(Args args) {
  for (const char* const arg : args) {
    if (std::string_view(arg).starts_with("--type=")) {
      return true;
    }
  }
  return false;
}

bool PrintVersion(Args args) {
  if (args.size() != 1) {
    return false;
  }
  const std::string_view arg(args.front());
  if (arg == "--version") {
    std::printf("%s %s\n", TMA_APP_NAME, TMA_VERSION);
    return true;
  }
  if (arg == "--version-browser") {
    std::printf("Chromium %s\n", TMA_CHROMIUM_VERSION);
    return true;
  }
#if defined(TMA_ENABLE_KMS_PREVIEW)
  if (arg == "--version-tms-media") {
    // preview=4 / overlay=3: the KMS preview/overlay bridge is only created for
    // a shell launched with --kms-bridge (TMS), so the launcher can refuse a
    // shell that would bind the bridge socket for every window it opens.
    std::printf("TMS_GPU_BRIDGE=3 preview=4 overlay=3\n");
    return true;
  }
#endif
  return false;
}

bool ValidUrl(std::string_view value) {
  if (value.empty() || value.size() > 8192) return false;
  const size_t colon = value.find(':');
  if (colon == std::string_view::npos || colon == 0) return false;
  const char first = value[0];
  if (!((first >= 'a' && first <= 'z') || (first >= 'A' && first <= 'Z'))) {
    return false;
  }
  for (size_t i = 1; i < colon; i++) {
    const char c = value[i];
    if (!((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') ||
          (c >= '0' && c <= '9') || c == '+' || c == '-' || c == '.')) {
      return false;
    }
  }
  for (char c : value) {
    const unsigned char u = static_cast<unsigned char>(c);
    if (u <= 0x20 || u == 0x7f) return false;
  }
  return true;
}

bool ValidAppId(std::string_view value) {
  if (value.empty() || value.size() > 64) return false;
  for (char c : value) {
    if (!((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') ||
          (c >= '0' && c <= '9') || c == '.' || c == '_' || c == '-')) {
      return false;
    }
  }
  return true;
}

bool ParseSize(std::string_view value, int* width, int* height) {
  const size_t x = value.find_first_of("xX");
  if (x == std::string_view::npos || x == 0 || x + 1 >= value.size()) {
    return false;
  }
  int w = 0;
  int h = 0;
  for (size_t i = 0; i < value.size(); i++) {
    if (i == x) continue;
    const char c = value[i];
    if (c < '0' || c > '9') return false;
    int* target = i < x ? &w : &h;
    *target = *target * 10 + (c - '0');
    if (*target > 16384) return false;
  }
  if (w < 64 || h < 64) return false;
  *width = w;
  *height = h;
  return true;
}

void RefuseArguments(Args args) {
  std::string joined;
  bool first = true;
  for (const char* const arg : args) {
    if (!first) {
      joined += ' ';
    }
    first = false;
    joined += arg;
  }
  std::fprintf(stderr,
               "error: TMA refused '%s'.\n"
               "       Every option must start with '--'.\n"
               "       Accepted: --version, --version-browser, --activate,\n"
               "       --open-url URL, --app-id ID, --size WxH, --kms-bridge.\n",
               joined.c_str());
}

bool ActivateExistingInstance() {
  return tma::SingleInstanceServer::Activate(tma::RuntimeAppId());
}

}  // namespace

int main(int argc, const char** argv) {
  const Args all{argv, static_cast<size_t>(argc)};
  const Args tail = all.subspan(1);
  const bool is_browser = !LaunchedByChromium(tail);
  bool custom_args = false;
  bool activate_requested = false;
  bool kms_bridge = false;
  std::string url;
  std::string app_id;
  int width = 0;
  int height = 0;

  if (!tail.empty() && is_browser) {
    if (PrintVersion(tail)) {
      return 0;
    }
    for (size_t i = 0; i < tail.size();) {
      const std::string_view arg(tail[i]);
      if (arg == "--activate") {
        activate_requested = true;
        custom_args = true;
        i++;
        continue;
      }
      // Only TMS renders a DRM/KMS preview; every other TMA window would just
      // bind the bridge socket and hold it for the whole session.
      if (arg == "--kms-bridge") {
        kms_bridge = true;
        custom_args = true;
        i++;
        continue;
      }
      if (arg == "--open-url" || arg == "--app-id" || arg == "--size") {
        if (i + 1 >= tail.size()) {
          RefuseArguments(tail);
          return 2;
        }
        const std::string_view value(tail[i + 1]);
        if (arg == "--open-url") {
          if (!ValidUrl(value)) {
            std::fprintf(stderr, "error: invalid URL: %s\n", tail[i + 1]);
            return 2;
          }
          url.assign(value);
        } else if (arg == "--app-id") {
          if (!ValidAppId(value)) {
            std::fprintf(stderr, "error: invalid app id: %s\n", tail[i + 1]);
            return 2;
          }
          app_id.assign(value);
        } else {
          if (!ParseSize(value, &width, &height)) {
            std::fprintf(stderr, "error: invalid size (expected WxH): %s\n",
                         tail[i + 1]);
            return 2;
          }
        }
        custom_args = true;
        i += 2;
        continue;
      }
      if (arg.starts_with("--open-url=")) {
        const std::string_view value = arg.substr(11);
        if (!ValidUrl(value)) {
          std::fprintf(stderr, "error: invalid URL: %s\n", tail[i]);
          return 2;
        }
        url.assign(value);
        custom_args = true;
        i++;
        continue;
      }
      if (arg.starts_with("--app-id=")) {
        const std::string_view value = arg.substr(9);
        if (!ValidAppId(value)) {
          std::fprintf(stderr, "error: invalid app id: %s\n", tail[i]);
          return 2;
        }
        app_id.assign(value);
        custom_args = true;
        i++;
        continue;
      }
      if (arg.starts_with("--size=")) {
        const std::string_view value = arg.substr(7);
        if (!ParseSize(value, &width, &height)) {
          std::fprintf(stderr, "error: invalid size (expected WxH): %s\n",
                       tail[i]);
          return 2;
        }
        custom_args = true;
        i++;
        continue;
      }
      RefuseArguments(tail);
      return 2;
    }
  }

  if (is_browser) {
    tma::SetKmsBridgeEnabled(kms_bridge);
    bool missing = false;
    if (app_id.empty()) {
      std::fprintf(stderr, "error: TMA requires --app-id ID\n");
      missing = true;
    } else {
      tma::SetRuntimeAppId(app_id);
    }
    if (!app_id.empty() && activate_requested && url.empty()) {
      if (ActivateExistingInstance()) {
        return 0;
      }
    }
    if (url.empty()) {
      std::fprintf(stderr, "error: TMA requires --open-url URL\n");
      missing = true;
    }
    if (width <= 0 || height <= 0) {
      std::fprintf(stderr, "error: TMA requires --size WxH\n");
      missing = true;
    }
    if (missing) {
      return 2;
    }
    tma::SetRuntimeWindowSize(width, height);
    tma::SetRequestedUrl(url);
  }

  tma::TmaMainDelegate delegate;
  content::ContentMainParams params(&delegate);
  std::vector<const char*> filtered_argv;
  if (custom_args) {
    filtered_argv.push_back(argv[0]);
    params.argc = 1;
    params.argv = filtered_argv.data();
  } else {
    params.argc = argc;
    params.argv = argv;
  }
  return content::ContentMain(std::move(params));
}
