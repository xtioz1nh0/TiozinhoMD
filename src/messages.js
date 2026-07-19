/**
 * Utilize este arquivo para definir as mensagens de boas-vindas e despedidas do grupo.
 * As mensagens podem conter a menção ao membro que entrou ou saiu do grupo.
 * Você pode personalizar as mensagens conforme necessário.
 *
 * Para colocar a menção ao membro, use "@member" na mensagem.
 *
 * @author Dev Gui
 */
export const welcomeMessage = "Olha só, o hospício aumentou KKKK Seja bem vindo, @member!";
export const exitMessage =
  "Eita, @member Saiu, cansou de visualizar as mensagens e não responder 😂";

export function clearChat() {
  return `🗑️${"\n".repeat(1891)}🗑️`;
}
