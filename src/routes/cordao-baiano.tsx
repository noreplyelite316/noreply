import { createFileRoute, useNavigate } from "@tanstack/react-router";
import { useEffect } from "react";

export const Route = createFileRoute("/cordao-baiano")({
  head: () => ({
    meta: [
      { title: "Cordão Baiano — ELITE316" },
      { name: "description", content: "Explore cordões Baianos em aço 316L." },
    ],
  }),
  component: CordaoBaianoRedirect,
});

function CordaoBaianoRedirect() {
  const navigate = useNavigate();

  useEffect(() => {
    navigate({ to: "/categoria/$slug", params: { slug: "cordao-baiano" }, replace: true });
  }, [navigate]);

  return null;
}
