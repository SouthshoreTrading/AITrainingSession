// show: serves the attendance page on the first free port from 3000 to 3005.
import { dirname, join } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { t } from "./i18n.ts";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const { startServer } = await import(pathToFileURL(join(root, "src", "server.ts")).href);

const ports = [3000, 3001, 3002, 3003, 3004, 3005];
for (const port of ports) {
  try {
    await startServer(port);
    console.log(t("PAGE_AT", { port }));
    console.log(t("OPEN_HINT"));
    break;
  } catch (error) {
    if ((error as { code?: string }).code !== "EADDRINUSE") throw error;
    if (port === ports[ports.length - 1]) {
      console.log(t("NO_PORT", { ports: ports.join(", ") }));
      process.exit(1);
    }
  }
}
