/**
 * Logs
 *
 * @author Dev Gui | Personalizado Por Tiozinho
 */
import pkg from "../../package.json" with { type: "json" };

let consoleNoiseFilterInstalled = false;

export function installConsoleNoiseFilter() {
  if (consoleNoiseFilterInstalled) {
    return;
  }

  const originalConsoleInfo = console.info.bind(console);

  console.info = (...args) => {
    if (args[0] === "Closing session:") {
      warningLog(
        "O WhatsApp fechou uma sessão criptografada antiga para renovar as chaves. Isso é um aviso normal da conexão e não indica erro no bot.",
      );
      return;
    }

    if (args[0] === "Removing old closed session:") {
      warningLog(
        "O WhatsApp removeu uma sessão criptografada antiga já fechada. Isso é limpeza normal do histórico de chaves e não indica erro no bot.",
      );
      return;
    }

    originalConsoleInfo(...args);
  };

  consoleNoiseFilterInstalled = true;
}

export function sayLog(message) {
  console.log("\x1b[35;1m⚡ Tiozinho ⚡ FALA ⚡\x1b[0m", message);
}

export function inputLog(message) {
  console.log("\x1b[37;1m🔌 Tiozinho 🔌 ENTRADA 🔌\x1b[0m", message);
}

export function infoLog(message) {
  console.log("\x1b[94;1m📡 Tiozinho 📡 INFO 📡\x1b[0m", message);
}

export function successLog(message) {
  console.log("\x1b[92;1m✅ Tiozinho ✅ SUCESSO ✅\x1b[0m", message);
}

export function errorLog(message) {
  console.log("\x1b[91;1m⚠️ Tiozinho ⚠️ ERRO ⚠️\x1b[0m", message);
}

export function warningLog(message) {
  console.log("\x1b[93;1m⚠ Tiozinho ⚠️ AVISO ⚠️\x1b[0m", message);
}

export function bannerLog() {
  console.clear();
  console.log("\x1b[35;1m╔════════════════════════════════════╗\x1b[0m");
  console.log("\x1b[35;1m║                                    ║\x1b[0m");
  console.log("\x1b[35;1m║          👾  TIOZINHO  👾          ║\x1b[0m");
  console.log("\x1b[35;1m║                                    ║\x1b[0m");
  console.log("\x1b[37;1m║      • DEV: Tiozinho •             ║\x1b[0m");
  console.log("\x1b[35;1m║                                    ║\x1b[0m");
  console.log("\x1b[35;1m╚════════════════════════════════════╝\x1b[0m\n\x1b[0m");
}
