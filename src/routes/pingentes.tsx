import { createFileRoute, useNavigate } from "@tanstack/react-router";
import { useEffect } from "react";

export const Route = createFileRoute("/pingentes")({
  head: () => ({
    meta: [
      { title: "Pingentes — ELITE316" },
      { name: "description", content: "Explore pingentes em aço 316L." },
    ],
  }),
  component: PingentesRedirect,
});

function PingentesRedirect() {
  const navigate = useNavigate();

  useEffect(() => {
    navigate({ to: "/categoria/$slug", params: { slug: "pingentes" }, replace: true });
  }, [navigate]);

  return null;
}
