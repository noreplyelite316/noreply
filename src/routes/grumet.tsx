import { createFileRoute, useNavigate } from "@tanstack/react-router";
import { useEffect } from "react";

export const Route = createFileRoute("/grumet")({
  head: () => ({
    meta: [
      { title: "Grumet — ELITE316" },
      { name: "description", content: "Explore correntes Grumet em aço 316L." },
    ],
  }),
  component: GrumetRedirect,
});

function GrumetRedirect() {
  const navigate = useNavigate();

  useEffect(() => {
    navigate({ to: "/categoria/$slug", params: { slug: "grumet" }, replace: true });
  }, [navigate]);

  return null;
}
