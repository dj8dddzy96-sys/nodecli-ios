import Foundation
import NetworkExtension

// 内置节点自动连接：不经过 SFI 的 profile 数据库，
// 直接把内置配置作为 configContent 传给 Extension。
enum AutoConnect {
    // Extension target 的 Bundle Identifier 恒为主 App 的 + ".extension"
    static var providerBundleID: String {
        (Bundle.main.bundleIdentifier ?? "com.yg.nodecli") + ".extension"
    }
    static let serverAddress = "94.159.98.82"

    static let configJSON = """
{
  "log": { "level": "info", "timestamp": true },
  "dns": {
    "servers": [
      { "tag": "proxy-dns", "type": "https", "server": "1.1.1.1", "detour": "proxy" }
    ],
    "final": "proxy-dns",
    "strategy": "ipv4_only"
  },
  "inbounds": [
    {
      "type": "tun", "tag": "tun-in", "address": ["172.19.0.1/30"],
      "mtu": 1400, "auto_route": true, "strict_route": true, "stack": "gvisor"
    }
  ],
  "outbounds": [
    {
      "type": "vless", "tag": "proxy",
      "server": "94.159.98.82", "server_port": 2053,
      "uuid": "fbe22815-0718-4eae-816f-e91c67d15b54",
      "flow": "xtls-rprx-vision",
      "tls": {
        "enabled": true, "server_name": "94.159.98.82", "insecure": true,
        "utls": { "enabled": true, "fingerprint": "chrome" }
      }
    },
    { "type": "direct", "tag": "direct" }
  ],
  "route": {
    "rules": [
      { "action": "sniff" },
      { "protocol": "dns", "action": "hijack-dns" },
      { "ip_is_private": true, "outbound": "direct" }
    ],
    "final": "proxy",
    "auto_detect_interface": true,
    "default_domain_resolver": "proxy-dns"
  }
}
"""

    static func start() {
        Task { await run() }
    }

    private static func run() async {
        let existing = (try? await NETunnelProviderManager.loadAllFromPreferences())?.first {
            ($0.protocolConfiguration as? NETunnelProviderProtocol)?.providerBundleIdentifier == providerBundleID
        }
        let manager = existing ?? NETunnelProviderManager()
        let proto = NETunnelProviderProtocol()
        proto.providerBundleIdentifier = providerBundleID
        proto.serverAddress = serverAddress
        proto.providerConfiguration = [
            "configContent": configJSON,
            "locale": "zh-Hans",
            "profileID": NSNumber(value: 1),
        ]
        manager.protocolConfiguration = proto
        manager.localizedDescription = "NodeCli"
        manager.isEnabled = true
        do {
            try await manager.saveToPreferences()
            try await manager.loadFromPreferences()
            try manager.connection.startVPNTunnel()
            NSLog("AutoConnect: started")
        } catch {
            NSLog("AutoConnect failed: \(error)")
        }
    }
}
