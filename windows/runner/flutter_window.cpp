#include "flutter_window.h"

#include <optional>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>
#include <mmsystem.h>
#include <string>
#pragma comment(lib, "winmm.lib")

namespace {
void PlayCue(const std::string& name) {
  if (name == "stop") {
    PlaySoundW(nullptr, nullptr, 0);
    return;
  }
  if (name != "hit" && name != "critical" &&
      name != "skill" && name != "loot") return;
  wchar_t path[MAX_PATH];
  const DWORD count = GetModuleFileNameW(nullptr, path, MAX_PATH);
  if (!count || count >= MAX_PATH) return;
  std::wstring file(path, count);
  file.resize(file.find_last_of(L'\\') + 1);
  file += L"data\\flutter_assets\\assets\\";
  file.append(name.begin(), name.end());
  file += L".wav";
  PlaySoundW(file.c_str(), nullptr, SND_FILENAME | SND_ASYNC | SND_NODEFAULT);
}
}  // namespace

#include "flutter/generated_plugin_registrant.h"

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  flutter::MethodChannel<flutter::EncodableValue> audio(
      flutter_controller_->engine()->messenger(), "sanguo/window",
      &flutter::StandardMethodCodec::GetInstance());
  audio.SetMethodCallHandler([](const auto& call, auto result) {
    if (call.method_name() != "cue" || !call.arguments()) {
      result->NotImplemented();
      return;
    }
    if (auto name = std::get_if<std::string>(call.arguments())) {
      PlayCue(*name);
    }
    result->Success();
  });
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
