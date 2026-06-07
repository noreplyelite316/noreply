import { Link } from "@tanstack/react-router";
import { Home, Grid, ShoppingCart } from "lucide-react";
import { useState } from "react";

export function MobileBottomNav() {
  const [open, setOpen] = useState(false);

  return (
    <div className="md:hidden fixed bottom-0 left-0 w-full z-50">
      <div className="mx-auto max-w-screen-lg">
        <div className="relative">
          <div
            role="dialog"
            aria-hidden={!open}
            className={`absolute bottom-14 left-1/2 -translate-x-1/2 z-50 w-[90%] rounded-md bg-card/95 border border-border p-2 shadow-elegant mobile-cats-panel ${open ? "open" : ""}`}
          >
            <div className="flex justify-around gap-2">
              <Link to="/categoria/$slug" params={{ slug: "grumet" }} className="px-3 py-2 text-sm text-foreground hover:text-gold">
                Grumet
              </Link>
              <Link to="/categoria/$slug" params={{ slug: "pingentes-aco-316l" }} className="px-3 py-2 text-sm text-foreground hover:text-gold">
                Pingentes
              </Link>
            </div>
          </div>

          <nav className="flex h-14 items-center justify-between border-t border-gold/30 bg-black/95 px-6">
            <Link to="/" className="flex flex-col items-center gap-1 text-xs text-platinum">
              <Home className="size-5 text-platinum" />
              <span>Início</span>
            </Link>

            <button
              onClick={() => setOpen((s) => !s)}
              aria-expanded={open}
              aria-label="Categorias"
              className="flex flex-col items-center gap-1 text-xs text-platinum"
            >
              <Grid className="size-5 text-platinum" />
              <span>Categorias</span>
            </button>

            <Link to="/checkout" className="flex flex-col items-center gap-1 text-xs text-platinum">
              <ShoppingCart className="size-5 text-platinum" />
              <span>Carrinho</span>
            </Link>
          </nav>
        </div>
      </div>
    </div>
  );
}

export default MobileBottomNav;
