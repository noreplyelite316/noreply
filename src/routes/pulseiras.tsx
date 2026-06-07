import { createFileRoute, useNavigate } from "@tanstack/react-router";
import { useEffect } from "react";

export const Route = createFileRoute("/pulseiras")({
  head: () => ({
    meta: [
      { title: "Pulseiras — ELITE316" },
      { name: "description", content: "Pulseiras em aço 316L. Explore a seleção Elite316." },
    ],
  }),
  component: PulseirasRedirect,
});

function PulseirasRedirect() {
  const navigate = useNavigate();

  useEffect(() => {
    navigate({ to: "/categoria/$slug", params: { slug: "pulseiras" }, replace: true });
  }, [navigate]);

  return null;
}
