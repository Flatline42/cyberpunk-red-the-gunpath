import { compilePack } from "@foundryvtt/foundryvtt-cli";
const [src, dest] = process.argv.slice(2);
await compilePack(src, dest, { log: true });
