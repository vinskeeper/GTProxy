# GTProxy (Enhanced & Maintained)

<p align="center">
  <img src="https://img.shields.io/badge/C%2B%2B-23-blue.svg?style=for-the-badge&logo=cplusplus" alt="C++23">
  <img src="https://img.shields.io/badge/CMake-3.24%2B-064F8C.svg?style=for-the-badge&logo=cmake" alt="CMake">
  <img src="https://img.shields.io/badge/Conan-2.0%2B-669933.svg?style=for-the-badge&logo=conan" alt="Conan">
  <img src="https://img.shields.io/badge/Lua-5.4-2C2D72.svg?style=for-the-badge&logo=lua" alt="Lua">
  <img src="https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge" alt="License">
</p>

An advanced, high-performance, and extensible **Growtopia Network Proxy** written in modern **C++23**. Designed for packet debugging, network reverse engineering, protocol analysis, and custom gameplay automation via a built-in Lua scripting engine.

> [!NOTE]  
> This repository is an updated, maintained, and fixed version based on the original [GTProxy by ZTzTopia](https://github.com/ZTzTopia/GTProxy). It includes stability improvements, modern dependency fixes, enhanced packet handling, and refined scripting capabilities.

---

## ✨ Features

- **🚀 Modern C++23 Architecture**: Fast, thread-safe, and clean code leveraging modern C++ standards, RAII, and `std::span` / `std::byte`.
- **📡 Packet Sniffing & Modification**: Complete interception and real-time modification of ENet raw packets, GamePackets, VariantPackets, and MessagePackets.
- **📜 Comprehensive Lua Scripting Engine**:
  - Powered by **Sol2** and **Lua 5.4**.
  - Event-driven packet hooks (`event.on`, `ctx:cancel()`, `send.to_server`, `send.to_client`).
  - Scheduler system for timed execution, delays, and background tasks (`scheduler.every`, `scheduler.after`).
  - Access to live world state, player inventory, object lists, and tile maps.
  - In-game custom proxy command registration via Lua.
- **🔒 Built-in Local HTTPS/HTTP Server**:
  - Emulates server metadata endpoints (`server_data.php`) with TLS/SSL support using LibreSSL.
  - Seamless redirection for modern login systems.
- **🌐 Sub-Server Redirection & DNS Resolution**:
  - Intelligent sub-server IP/port switching and dynamic DNS resolving (Cloudflare, Google, System).
- **🎮 Built-in Proxy Commands**:
  - `/proxy` - View proxy information and active status.
  - `/warp <world>` - Fast world warp shortcut.
  - `/nick <name>` - Change visual nickname.
  - `/skin <id>` - Modify local player skin color.
  - `/debug` - Toggle detailed packet logging on/off.
  - `/exit` - Disconnect from the current server.
  - `/help` - List all registered proxy commands.
- **📦 Items Database Parser**: Decodes and inspects local `items.dat` for item lookups and metadata.
- **🔍 ImHex Pattern Support**: Includes `patterns/packet.hexpat` for binary packet inspection in ImHex.
- **🧪 Unit Testing**: Built-in test suite powered by Google Test (`gtest`).

---

## 📂 Project Structure

```text
GTProxy/
├── cmake/              # CMake modules and Conan integration
├── lib/                # Submodules (enet, cpp-httplib)
├── patterns/           # ImHex binary pattern files
├── resources/          # SSL certificates and items.dat database
├── scripts/            # Lua automation scripts and test macros
├── src/
│   ├── command/        # Command handler & built-in proxy commands
│   ├── core/           # Core proxy logic, config, scheduler, and HTTPS server
│   ├── event/          # Event dispatcher system (eventpp)
│   ├── item/           # Item definition and database parser
│   ├── network/        # ENet client/server connection wrappers & DNS
│   ├── packet/         # Packet types, variant encoders, and packet registries
│   ├── player/         # Player entity state management
│   ├── scripting/      # Sol2 Lua bindings and script engine
│   ├── utils/          # ByteStream, TextParse, cryptography, and formatting
│   └── world/          # World, tile map, and dropped objects management
└── tests/              # Google Test unit tests
```

---

## 🛠️ Prerequisites

Before building GTProxy, make sure you have the following installed:

- **C++ Compiler** with full **C++23** support:
  - **Windows**: Visual Studio 2022 (MSVC v143+) with C++ Desktop Development workload.
  - **Linux**: GCC 13+ or Clang 16+.
  - **macOS**: Apple Clang 15+ or LLVM.
- **CMake** (v3.24 or higher) -> [Download CMake](https://cmake.org/download/)
- **Python 3.8+** (with `pip`) -> [Download Python](https://www.python.org/downloads/)
- **Conan Package Manager (v2.0+)**:
  ```bash
  pip install "conan>=2.0"
  ```

---

## 🔨 Build Instructions

### 1. Clone the Repository

Clone with submodules to ensure all dependencies in `lib/` are fetched:

```bash
git clone --recurse-submodules https://github.com/vinskeeper/GTProxy.git
cd GTProxy
```

> If already cloned without submodules, run:
> ```bash
> git submodule update --init --recursive
> ```

### 2. Configure Conan Profile (First time only)

Detect your default system build profile:

```bash
conan profile detect --force
```

### 3. Build with CMake

#### Windows (Command Line / PowerShell)

```powershell
# Configure (Conan will automatically install dependencies)
cmake -B build -DCMAKE_BUILD_TYPE=Release

# Compile
cmake --build build --config Release
```

#### Linux / macOS

```bash
# Configure
cmake -B build -DCMAKE_BUILD_TYPE=Release

# Compile
cmake --build build --config Release -j$(nproc 2>/dev/null || sysctl -n hw.ncpu)
```

The compiled executable `Proxy` (or `Proxy.exe`) and necessary assets (`resources/`, `scripts/`) will be located in the `build/src/` directory.

---

## 🚀 Running & Setup

### 1. Configuration (`config.json`)

On startup, GTProxy reads configuration from `config.json`. If missing, a default configuration is generated:

```json
{
  "server": {
    "address": "www.growtopia1.com",
    "port": 16999
  },
  "client": {
    "game_version": "5.39",
    "protocol": 225,
    "dns_server": "cloudflare"
  },
  "log": {
    "print_message": true,
    "print_game_update_packet": false,
    "print_variant": true,
    "print_extra": true
  },
  "command": {
    "prefix": "/"
  }
}
```

### 2. Redirecting the Growtopia Client

To route your game traffic through GTProxy:

1. **Hosts File Redirection** (Run your text editor as Administrator):
   - Open `C:\Windows\System32\drivers\etc\hosts` (Windows) or `/etc/hosts` (Linux/macOS).
   - Add the following lines:
     ```text
     127.0.0.1 growtopia1.com
     127.0.0.1 growtopia2.com
     127.0.0.1 www.growtopia1.com
     127.0.0.1 www.growtopia2.com
     ```
2. **Start GTProxy**:
   ```bash
   ./build/src/Proxy
   ```
3. **Launch Growtopia**: The game will connect through the local proxy server.

---

## 🧪 Running Unit Tests

GTProxy includes automated tests using Google Test:

```bash
# Run all tests using CTest
ctest --test-dir build --output-on-failure

# Or execute test binary directly
./build/tests/GTProxy_tests
```

---

## 📜 Lua Scripting Quickstart

Place custom `.lua` scripts in the `scripts/` directory. They are loaded automatically on startup.

```lua
-- Example: Listen for chat messages and respond
event.on("client:SendToServer", function(ctx)
    if ctx:has_packet() then
        local pkt = ctx:parse()
        if pkt.type == packet.PacketType.MESSAGE_CHAT then
            logger.info("Chat sent: {}", pkt.text)
        end
    end
end)

-- Example: Register a custom command
command.register("ping", "Replies with pong", function(args)
    logger.info("Pong!")
end)
```

For complete Lua scripting documentation and available APIs, refer to [scripts/AGENTS.md](scripts/AGENTS.md).

---

## 🤝 Credits & Acknowledgements

- **[ZTzTopia](https://github.com/ZTzTopia)** – Original creator of GTProxy.
- **[ENet](http://enet.bespin.org/)** – Reliable UDP networking library.
- **[Sol2](https://github.com/ThePhD/sol2)** & **[Lua](https://www.lua.org/)** – C++ Lua binding library.
- **[spdlog](https://github.com/gabime/spdlog)** & **[fmt](https://github.com/fmtlib/fmt)** – Fast C++ logging and formatting.
- **[glaze](https://github.com/stephenberry/glaze)** – JSON reading and writing.
- **[eventpp](https://github.com/wqking/eventpp)** – C++ event dispatcher library.
- **[cpp-httplib](https://github.com/yhirose/cpp-httplib)** – HTTP/HTTPS server library.

---

## 📄 License

This project is licensed under the [MIT License](LICENSE).
