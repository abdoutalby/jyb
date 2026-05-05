import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import {
  Dialog, DialogContent, DialogDescription, DialogHeader, DialogTitle,
} from "@/components/ui/dialog";
import { ordersApi } from "@/lib/api";
import { useActiveRestaurantId } from "@/lib/active-restaurant";
import { PageHeader } from "@/components/PageHeader";
import { ErrorState, LoadingState, EmptyState } from "@/components/States";
import { OrderStatusBadge } from "@/components/StatusBadges";
import { PaginationBar } from "@/components/PaginationBar";
import { NoActiveRestaurant } from "@/components/NoActiveRestaurant";
import { toast } from "sonner";
import type { OrderDTO, OrderStatus } from "@/lib/api-types";

const NEXT: Partial<Record<OrderStatus, OrderStatus[]>> = {
  PENDING:   ["CONFIRMED", "CANCELLED"],
  CONFIRMED: ["PREPARING", "CANCELLED"],
  PREPARING: ["READY", "CANCELLED"],
  READY:     ["PICKED_UP"],
  PICKED_UP: ["DELIVERED"],
};

function fmt(n: number) { return `$${n.toFixed(2)}`; }
function fmtTime(s?: string) { return s ? new Date(s).toLocaleString() : "—"; }

export default function OwnerOrders() {
  const qc = useQueryClient();
  const [activeId] = useActiveRestaurantId();
  const [page, setPage] = useState(0);
  const [open, setOpen] = useState<OrderDTO | null>(null);

  const { data, isLoading, error, refetch } = useQuery({
    queryKey: ["owner", "orders", activeId, page],
    queryFn: () => ordersApi.restaurantOrders(activeId!, { page, size: 20 }),
    enabled: !!activeId,
    refetchInterval: 15_000,
  });

  const updateStatus = useMutation({
    mutationFn: ({ id, status }: { id: string; status: OrderStatus }) =>
      ordersApi.updateStatus(id, { status }),
    onSuccess: () => {
      toast.success("Status updated");
      qc.invalidateQueries({ queryKey: ["owner", "orders"] });
      setOpen(null);
    },
    onError: (e: Error) => toast.error(e.message),
  });

  if (!activeId) return (<><PageHeader title="Orders" /><NoActiveRestaurant /></>);

  return (
    <div>
      <PageHeader title="Orders" description="Incoming orders for your active restaurant (auto-refreshes)" />
      {isLoading && <LoadingState />}
      {error && <ErrorState error={error} onRetry={() => refetch()} />}
      {data && data.empty && <EmptyState title="No orders yet" />}

      {data && !data.empty && (
        <Card className="shadow-soft">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Order</TableHead>
                <TableHead>Customer</TableHead>
                <TableHead>Status</TableHead>
                <TableHead>Created</TableHead>
                <TableHead className="text-right">Total</TableHead>
                <TableHead className="text-right">Actions</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {data.content.map(o => {
                const next = NEXT[o.status] ?? [];
                return (
                  <TableRow key={o.id} className="cursor-pointer" onClick={() => setOpen(o)}>
                    <TableCell className="font-mono text-xs text-muted-foreground">{o.id.slice(0, 8)}…</TableCell>
                    <TableCell>{o.customerName ?? "—"}</TableCell>
                    <TableCell><OrderStatusBadge status={o.status} /></TableCell>
                    <TableCell className="text-sm text-muted-foreground">{fmtTime(o.createdAt)}</TableCell>
                    <TableCell className="text-right font-medium">{fmt(o.total)}</TableCell>
                    <TableCell className="text-right" onClick={e => e.stopPropagation()}>
                      <div className="flex flex-wrap justify-end gap-1">
                        {next.map(s => (
                          <Button key={s} size="sm" variant={s === "CANCELLED" ? "outline" : "default"}
                            className={s === "CANCELLED" ? "text-destructive hover:text-destructive" : ""}
                            disabled={updateStatus.isPending}
                            onClick={() => updateStatus.mutate({ id: o.id, status: s })}>
                            {s.replace("_", " ")}
                          </Button>
                        ))}
                      </div>
                    </TableCell>
                  </TableRow>
                );
              })}
            </TableBody>
          </Table>
        </Card>
      )}
      <PaginationBar page={data} onChange={setPage} />

      <Dialog open={!!open} onOpenChange={o => { if (!o) setOpen(null); }}>
        <DialogContent className="max-w-lg">
          <DialogHeader>
            <DialogTitle>Order details</DialogTitle>
            <DialogDescription className="font-mono text-xs">{open?.id}</DialogDescription>
          </DialogHeader>
          {open && (
            <div className="space-y-4">
              <div className="flex items-center justify-between">
                <OrderStatusBadge status={open.status} />
                <span className="text-sm text-muted-foreground">{fmtTime(open.createdAt)}</span>
              </div>

              <Card className="shadow-none">
                <CardHeader className="py-3"><CardTitle className="text-sm">Items</CardTitle></CardHeader>
                <CardContent className="space-y-1 text-sm">
                  {open.items?.map(it => (
                    <div key={it.id} className="flex justify-between">
                      <span>{it.quantity}× {it.itemName}</span>
                      <span className="text-muted-foreground">{fmt(it.lineTotal)}</span>
                    </div>
                  ))}
                </CardContent>
              </Card>

              <div className="space-y-1 text-sm">
                <div className="flex justify-between"><span className="text-muted-foreground">Subtotal</span><span>{fmt(open.subtotal)}</span></div>
                <div className="flex justify-between"><span className="text-muted-foreground">Delivery</span><span>{fmt(open.deliveryFee)}</span></div>
                <div className="flex justify-between font-medium"><span>Total</span><span>{fmt(open.total)}</span></div>
              </div>

              {(open.deliveryStreet || open.deliveryCity) && (
                <div>
                  <p className="text-xs uppercase tracking-wider text-muted-foreground">Delivery</p>
                  <p className="text-sm">{[open.deliveryStreet, open.deliveryCity, open.deliveryPostalCode].filter(Boolean).join(", ")}</p>
                </div>
              )}
              {open.specialInstructions && (
                <div>
                  <p className="text-xs uppercase tracking-wider text-muted-foreground">Notes</p>
                  <p className="text-sm">{open.specialInstructions}</p>
                </div>
              )}

              <div className="flex flex-wrap gap-2 pt-2">
                {(NEXT[open.status] ?? []).map(s => (
                  <Button key={s} size="sm" variant={s === "CANCELLED" ? "outline" : "default"}
                    className={s === "CANCELLED" ? "text-destructive hover:text-destructive" : ""}
                    disabled={updateStatus.isPending}
                    onClick={() => updateStatus.mutate({ id: open.id, status: s })}>
                    Mark as {s.replace("_", " ")}
                  </Button>
                ))}
              </div>
            </div>
          )}
        </DialogContent>
      </Dialog>
    </div>
  );
}
