import Darwin
import SwiftUI

struct ServerEntry: Identifiable, Hashable {
    let id: String
    let name: String
    let port: String
    let path: String
    let hostType: HostType

    enum HostType {
        case r36s
        case a520f
    }
}

struct ContentView: View {
    @AppStorage("r36s_ip") private var r36sIP = "192.168.1.100"
    @AppStorage("a5_ip") private var a5IP = "192.168.1.101"

    @State private var selectedTab = 0
    @State private var selectedServerID = "web"
    @State private var reloadToken = 0
    @State private var r36sOnline: Bool? = nil
    @State private var checking = false
    @State private var scanning = false
    @State private var scanMessage = ""

    private let servers: [ServerEntry] = [
        ServerEntry(id: "web", name: "R36S Web", port: "80", path: "/", hostType: .r36s),
        ServerEntry(id: "setup", name: "Setup Code", port: "80", path: "/setup", hostType: .r36s),
        ServerEntry(id: "tips", name: "Tips v1.0", port: "8080", path: "/", hostType: .r36s),
        ServerEntry(id: "founder", name: "Founder", port: "8081", path: "/", hostType: .r36s),
        ServerEntry(id: "monitor", name: "Monitor", port: "8082", path: "/", hostType: .r36s),
        ServerEntry(id: "ai", name: "Micro AI", port: "8083", path: "/", hostType: .r36s),
        ServerEntry(id: "a5nh", name: "A5 NetHunter", port: "8080", path: "/", hostType: .a520f),
    ]

    private let bg = Color(red: 0.027, green: 0.035, blue: 0.075)
    private let card = Color(red: 0.055, green: 0.078, blue: 0.141)
    private let cyan = Color(red: 0.0, green: 0.96, blue: 0.83)
    private let pink = Color(red: 1.0, green: 0.165, blue: 0.52)

    var body: some View {
        TabView(selection: $selectedTab) {
            dashboardTab
                .tabItem { Label("Dashboard", systemImage: "gamecontroller.fill") }
                .tag(0)

            liveScreenTab
                .tabItem { Label("Live Screen", systemImage: "display") }
                .tag(1)

            serversTab
                .tabItem { Label("Servers", systemImage: "server.rack") }
                .tag(2)

            settingsTab
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(3)
        }
        .tint(cyan)
        .onAppear { pingR36S() }
    }

    private var dashboardTab: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    VStack(spacing: 10) {
                        Text("CARLITO R36S")
                            .font(.system(size: 28, weight: .black, design: .rounded))
                            .foregroundStyle(cyan)
                        Text("iPhone 16 Companion • Kernel 6.12 ARM64")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        HStack(spacing: 8) {
                            Circle()
                                .fill(r36sOnline == true ? Color.green : (r36sOnline == false ? pink : Color.yellow))
                                .frame(width: 10, height: 10)
                            Text(statusText)
                                .font(.footnote.bold())
                            Spacer()
                            Button(checking ? "..." : "Ping") {
                                pingR36S()
                            }
                            .font(.caption.bold())
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(cyan.opacity(0.18))
                            .foregroundStyle(cyan)
                            .clipShape(Capsule())

                            Button(scanning ? "Scanning..." : "Auto-Find") {
                                Task { await scanWiFiForR36S() }
                            }
                            .disabled(scanning)
                            .font(.caption.bold())
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(pink.opacity(0.22))
                            .foregroundStyle(pink)
                            .clipShape(Capsule())
                        }
                        .padding(.top, 4)

                        if !scanMessage.isEmpty {
                            Text(scanMessage)
                                .font(.caption)
                                .foregroundStyle(.yellow)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding()
                    .background(card)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(cyan.opacity(0.25), lineWidth: 1))

                    VStack(alignment: .leading, spacing: 12) {
                        Text("QUICK JUMP")
                            .font(.caption.bold())
                            .foregroundStyle(cyan)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            quickButton("Live Screen", icon: "play.tv.fill", color: cyan) {
                                selectedTab = 1
                            }
                            quickButton("Setup Code", icon: "lock.shield.fill", color: .green) {
                                selectedServerID = "setup"
                                selectedTab = 2
                            }
                            quickButton("Carlito Micro AI", icon: "cpu.fill", color: pink) {
                                selectedServerID = "ai"
                                selectedTab = 2
                            }
                            quickButton("Founder Page", icon: "person.crop.circle.fill", color: .purple) {
                                selectedServerID = "founder"
                                selectedTab = 2
                            }
                            quickButton("System Monitor", icon: "waveform.path.ecg", color: .blue) {
                                selectedServerID = "monitor"
                                selectedTab = 2
                            }
                            quickButton("A5 NetHunter", icon: "antenna.radiowaves.left.and.right", color: .orange) {
                                selectedServerID = "a5nh"
                                selectedTab = 2
                            }
                        }
                    }
                    .padding()
                    .background(card)
                    .clipShape(RoundedRectangle(cornerRadius: 18))

                    VStack(alignment: .leading, spacing: 6) {
                        Text("ACTIVE TARGETS")
                            .font(.caption.bold())
                            .foregroundStyle(cyan)
                        Text("R36S IP: \(r36sIP)")
                            .font(.system(.footnote, design: .monospaced))
                        Text("Galaxy A5 IP: \(a5IP)")
                            .font(.system(.footnote, design: .monospaced))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(card)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                }
                .padding()
            }
            .background(bg.ignoresSafeArea())
            .navigationTitle("Carlito R36S v1.1")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var liveScreenTab: some View {
        VStack(spacing: 0) {
            HStack {
                Text("R36S Live Screen (\(r36sIP))")
                    .font(.headline)
                    .foregroundStyle(cyan)
                Spacer()
                Button {
                    reloadToken += 1
                } label: {
                    Label("Reload", systemImage: "arrow.clockwise")
                        .font(.caption.bold())
                }
                .buttonStyle(.borderedProminent)
                .tint(cyan)
                .foregroundStyle(.black)
            }
            .padding(12)
            .background(card)

            WebView(urlString: "http://\(r36sIP)/", reloadToken: reloadToken)
        }
        .background(bg.ignoresSafeArea())
    }

    private var serversTab: some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(servers) { srv in
                        Button(srv.name) {
                            selectedServerID = srv.id
                        }
                        .font(.caption.bold())
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(selectedServerID == srv.id ? cyan : card)
                        .foregroundStyle(selectedServerID == srv.id ? .black : .white)
                        .clipShape(Capsule())
                    }
                    Button {
                        reloadToken += 1
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .padding(8)
                            .background(card)
                            .foregroundStyle(cyan)
                            .clipShape(Circle())
                    }
                }
                .padding(10)
            }
            .background(bg)

            WebView(urlString: currentServerURL, reloadToken: reloadToken)
        }
        .background(bg.ignoresSafeArea())
    }

    private var settingsTab: some View {
        NavigationStack {
            Form {
                Section("Device IPs") {
                    TextField("R36S IP", text: $r36sIP)
                        .keyboardType(.numbersAndPunctuation)
                    TextField("Galaxy A5 IP", text: $a5IP)
                        .keyboardType(.numbersAndPunctuation)
                    Button("Auto-Find R36S on Wi-Fi") {
                        Task { await scanWiFiForR36S() }
                    }
                }
                Section("Founder") {
                    Text("Carlito Zerbonia")
                        .font(.headline)
                    Link("github.com/carlitozerbonia-del", destination: URL(string: "https://github.com/carlitozerbonia-del")!)
                }
            }
            .scrollContentBackground(.hidden)
            .background(bg)
            .navigationTitle("Settings")
        }
    }

    private var currentServerURL: String {
        let srv = servers.first(where: { $0.id == selectedServerID }) ?? servers[0]
        let host = (srv.hostType == .r36s) ? r36sIP : a5IP
        return srv.port == "80" ? "http://\(host)\(srv.path)" : "http://\(host):\(srv.port)\(srv.path)"
    }

    private var statusText: String {
        if r36sOnline == true { return "Online: \(r36sIP)" }
        if r36sOnline == false { return "Offline: \(r36sIP)" }
        return "Tap Ping or Auto-Find"
    }

    private func quickButton(_ title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                Text(title)
                    .font(.caption.bold())
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(color.opacity(0.16))
            .foregroundStyle(color)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(color.opacity(0.45), lineWidth: 1))
        }
    }

    private func pingR36S() {
        guard let url = URL(string: "http://\(r36sIP):8082/") else {
            r36sOnline = false
            return
        }
        checking = true
        var req = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 2.5)
        req.httpMethod = "GET"
        URLSession.shared.dataTask(with: req) { _, resp, err in
            DispatchQueue.main.async {
                checking = false
                if let http = resp as? HTTPURLResponse, (200...399).contains(http.statusCode), err == nil {
                    r36sOnline = true
                } else {
                    r36sOnline = false
                }
            }
        }.resume()
    }

    private func localSubnetPrefix() -> String? {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let first = ifaddr else { return nil }
        defer { freeifaddrs(ifaddr) }

        var ptr: UnsafeMutablePointer<ifaddrs>? = first
        while let cur = ptr {
            let flags = Int32(cur.pointee.ifa_flags)
            if (flags & (IFF_UP | IFF_RUNNING | IFF_LOOPBACK)) == (IFF_UP | IFF_RUNNING),
               let addr = cur.pointee.ifa_addr,
               addr.pointee.sa_family == UInt8(AF_INET) {
                let name = String(cString: cur.pointee.ifa_name)
                if name == "en0" || name.hasPrefix("en") {
                    var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                    if getnameinfo(addr, socklen_t(addr.pointee.sa_len), &hostname, socklen_t(hostname.count), nil, 0, NI_NUMERICHOST) == 0 {
                        let ip = String(cString: hostname)
                        let parts = ip.split(separator: ".")
                        if parts.count == 4 {
                            return "\(parts[0]).\(parts[1]).\(parts[2])"
                        }
                    }
                }
            }
            ptr = cur.pointee.ifa_next
        }
        return nil
    }

    private func probeR36SHost(_ ip: String) async -> String? {
        guard let url = URL(string: "http://\(ip):8082/") else { return nil }
        var req = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 1.5)
        req.httpMethod = "GET"
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            if let http = resp as? HTTPURLResponse, http.statusCode == 200,
               let body = String(data: data, encoding: .utf8),
               body.contains("R36S") {
                return ip
            }
        } catch {}
        return nil
    }

    @MainActor
    private func scanWiFiForR36S() async {
        guard !scanning else { return }
        scanning = true
        scanMessage = "Scanning local Wi-Fi subnet..."
        defer { scanning = false }

        let prefix = localSubnetPrefix() ?? "192.168.1"
        scanMessage = "Scanning \(prefix).1–254 for R36S..."

        let foundIP: String? = await withTaskGroup(of: String?.self) { group in
            for host in 1...254 {
                let candidate = "\(prefix).\(host)"
                group.addTask {
                    await probeR36SHost(candidate)
                }
            }
            for await result in group {
                if let ip = result {
                    group.cancelAll()
                    return ip
                }
            }
            return nil
        }

        if let ip = foundIP {
            r36sIP = ip
            r36sOnline = true
            scanMessage = "Found R36S at \(ip)!"
            reloadToken += 1
        } else {
            scanMessage = "No R36S found on \(prefix).x (check Wi-Fi or enter IP in Settings)."
        }
    }
}
