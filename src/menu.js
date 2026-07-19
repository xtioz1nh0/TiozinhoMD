/**
 * Menu do bot
 *
 * @author Dev Gui | Design personalizado Tiozinho
 */
import pkg from "../package.json" with { type: "json" };
import { BOT_NAME } from "./config.js";
import { getPrefix } from "./utils/database.js";
import { readMore } from "./utils/index.js";

export function menuMessage(groupJid) {
  const date = new Date();
  const prefix = getPrefix(groupJid);

  return `╔═════⛧ೋ☠️ೋ⛧═════╗
      👾 T I O Z I N H O 👾
╚═════⛧ೋ☠️ೋ⛧═════╝

〔 📂 MENUS 〕

┌───────────────⛧
│⛧ 👾 /menuadm
│⛧ 👾 /menubn
│⛧ 👾 /menudono
│⛧ 👾 /menudown
│⛧ 👾 /menugp
│⛧ 👾 /menufig
│⛧ 👾 /menusticker
│⛧ 👾 /menulogos
│⛧ 👾 /menudl
│⛧ 👾 /menusearch
│⛧ 👾 /menurpg
│⛧ 👾 /menugames
│⛧ 👾 /menuanime
│⛧ 👾 /menutools
│⛧ 👾 /menuaudio
│⛧ 👾 /menuia
│⛧ 👾 /menupremium
│⛧ 👾 /menu18
│⛧ 👾 /menuowner
│⛧ 👾 /menuvip
│⛧ 👾 /menuconfig
│⛧ 👾 /menuextras
└───────────────⛧

╔═════⛧ೋ☠️ೋ⛧═════╗
      👾 TIOZINHO BOT 👾
    `Criador@991585418`
╚═════⛧ೋ☠️ೋ⛧═════╝${readMore()}`;
}
