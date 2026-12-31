// Owner: Time And Time Studio

#ifndef TMA_BROWSER_TMA_BRIDGE_SOCKET_PATH_H_
#define TMA_BROWSER_TMA_BRIDGE_SOCKET_PATH_H_

#include <unistd.h>

#include <cstdlib>
#include <string>

#include "base/strings/stringprintf.h"
#include "tma/app/tma_single_instance.h"

namespace tma {

// The KMS preview and overlay bridges used one socket per user,
// $XDG_RUNTIME_DIR/tms-kms-preview-<uid>.sock, so the first TMA window to open
// owned it for the whole login session. A second TM-Forge window (TMS opened
// while TML is running) could never bind it: CreatePreviewListener() gives up
// as soon as the probe connect() succeeds, no receiver thread ever starts, and
// the media engine keeps feeding the other app's window — a permanently grey
// preview while previewDropped climbs. TML does not use KMS at all and still
// held the socket, because every window created its listener at construction.
//
// Scope both bridge sockets to the runtime app id that tma_main.cc reads from
// --app-id so windows of different apps never share a bridge. The id is
// sanitized to [A-Za-z0-9._-] and capped so the result always fits
// sockaddr_un::sun_path; when nothing usable is left the legacy per-user path
// is kept so a launch without --app-id behaves exactly as before.
inline std::string BridgeSocketPath(const char* kind, uid_t uid) {
  const char* runtime_dir = std::getenv("XDG_RUNTIME_DIR");
  if (!runtime_dir || runtime_dir[0] != '/') return {};
  std::string app_id;
  for (const char c : RuntimeAppId()) {
    if (app_id.size() >= 24) break;
    if ((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') ||
        (c >= '0' && c <= '9') || c == '.' || c == '_' || c == '-') {
      app_id.push_back(c);
    }
  }
  std::string path = base::StringPrintf("%s/tms-kms-%s-%u", runtime_dir, kind,
                                        static_cast<unsigned>(uid));
  if (!app_id.empty()) path += "-" + app_id;
  path += ".sock";
  return path;
}

}  // namespace tma

#endif  // TMA_BROWSER_TMA_BRIDGE_SOCKET_PATH_H_
