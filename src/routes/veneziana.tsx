import { createFileRoute, useNavigate } from "@tanstack/react-router";
import { useEffect } from "react";

export const Route = createFileRoute("/veneziana")({
  head: () => ({
    meta: [
      { title: "Veneziana — ELITE316" },
      { name: "description", content: "Explore correntes Veneziana em aço 316L." },
    ],
  }),
  component: VenezianaRedirect,
});

function VenezianaRedirect() {
  const navigate = useNavigate();

  useEffect(() => {
    navigate({ to: "/categoria/$slug", params: { slug: "veneziana" }, replace: true });
  }, [navigate]);

  return null;
}
