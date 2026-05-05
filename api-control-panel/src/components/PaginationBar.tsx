import { Button } from "@/components/ui/button";
import { ChevronLeft, ChevronRight } from "lucide-react";
import type { Page } from "@/lib/api-types";

interface Props<T> {
  page: Page<T> | undefined;
  onChange: (page: number) => void;
}
export function PaginationBar<T>({ page, onChange }: Props<T>) {
  if (!page || page.totalPages <= 1) return null;
  return (
    <div className="mt-4 flex items-center justify-between text-sm text-muted-foreground">
      <span>
        Page {page.number + 1} of {page.totalPages} · {page.totalElements} total
      </span>
      <div className="flex gap-2">
        <Button variant="outline" size="sm" disabled={page.first} onClick={() => onChange(page.number - 1)}>
          <ChevronLeft className="h-4 w-4" /> Prev
        </Button>
        <Button variant="outline" size="sm" disabled={page.last} onClick={() => onChange(page.number + 1)}>
          Next <ChevronRight className="h-4 w-4" />
        </Button>
      </div>
    </div>
  );
}
