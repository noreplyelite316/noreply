import OpenAI from "openai";

const openai = new OpenAI({ apiKey: process.env.OPENAI_API_KEY });

async function perguntarIA() {
  if (!process.env.OPENAI_API_KEY) {
    console.error("Erro: defina a variável de ambiente OPENAI_API_KEY");
    process.exit(1);
  }

  const resposta = await openai.chat.completions.create({
    model: "gpt-4o-mini",
    messages: [{ role: "user", content: "Como criar um script de automação?" }],
  });

  console.log(resposta?.choices?.[0]?.message?.content ?? JSON.stringify(resposta, null, 2));
}

perguntarIA().catch((err) => {
  console.error(err);
  process.exit(1);
});
