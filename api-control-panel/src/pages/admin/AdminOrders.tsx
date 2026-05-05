import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import {
  Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle,
} from "@/components/ui/dialog";
import { adminApi } from "@/lib/api";
import { PageHeader } from "@/components/PageHeader";
import { OrderStatusBadge } from "@/components/StatusBadges";
import { ErrorState, LoadingState, EmptyState } from "@/components/States";
import { PaginationBar } from "@/components/PaginationBar";
import { toast } from "sonner";
import type { OrderDTO, OrderStatus } from "@/lib/api-types";
import { UserPlus } from "lucide-react";

const STATUSES: (OrderStatus | "ALL")[] = ["ALL", "PENDING", "CONFIRMED", "PREPARING", "READY", "PICKED_UP", "DELIVERED", "CANCELLED"];

function fmtMoney(n: number) { return `$${n.toFixed(2)}`; }

export default function AdminOrders() {
  const qc = useQueryClient();
  const [page, setPage] = useState(0);
  const [status, setStatus] = useState<OrderStatus | "ALL">("ALL");
  const [assigning, setAssigning] = useState<OrderDTO | null>(null);
  const [driverId, setDriverId] = useState("");

  const { data, isLoading, error, refetch } = useQuery({
    queryKey: ["admin", "orders", page, status],
    queryFn: () => adminApi.listOrders({ page, size: 20, status: status === "ALL" ? undefined : status }),
  });

  const assign = useMutation({
    mutationFn: ({ orderId, driverId }: { orderId: string; driverId: string }) =>
      adminApi.assignDriver(orderId, driverId),
    onSuccess: () => {
      toast.success("Driver assigned");
      qc.invalidateQueries({ queryKey: ["admin", "orders"] });
      setAssigning(null);
      setDriverId("");
    },
    onError: (e: Error) => toast.error(e.message),
  });

  return (
    <div>
      <PageHeader
        title="Orders"
        description="All platform orders"
        actions={
          <Select value={status} onValueChange={v => { setStatus(v as OrderStatus | "ALL"); setPage(0); }}>
            <SelectTrigger className="w-48"><SelectValue /></SelectTrigger>
            <SelectContent>
              {STATUSES.map(s => <SelectItem key={s} value={s}>{s === "ALL" ? "All statuses" : s.replace("_", " ")}</SelectItem>)}
            </SelectContent>
          </Select>
        }
      />
      {isLoading && <LoadingState />}
      {error && <ErrorState error={error} onRetry={() => refetch()} />}
      {data && data.empty && <EmptyState title="No orders match" />}
      {data && !data.empty && (
        <Card className="shadow-soft">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Order</TableHead>
                <TableHead>Restaurant</TableHead>
                <TableHead>Customer</TableHead>
                <TableHead>Driver</TableHead>
                <TableHead>Status</TableHead>
                <TableHead className="text-right">Total</TableHead>
                <TableHead className="text-right">Actions</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {data.content.map(o => (
                <TableRow key={o.id}>
                  <TableCell className="font-mono text-xs text-muted-foreground">{o.id.slice(0, 8)}…</TableCell>
                  <TableCell>{o.restaurantName ?? "—"}</TableCell>
                  <TableCell>{o.customerName ?? "—"}</TableCell>
                  <TableCell className="text-muted-foreground">{o.driverName ?? "Unassigned"}</TableCell>
                  <TableCell><OrderStatusBadge status={o.status} /></TableCell>
                  <TableCell className="text-right font-medium">{fmtMoney(o.total)}</TableCell>
                  <TableCell className="text-right">
                    {(o.status === "READY" || o.status === "CONFIRMED" || o.status === "PREPARING") && !o.driverId && (
                      <Button size="sm" variant="outline" onClick={() => setAssigning(o)}>
                        <UserPlus className="mr-1 h-4 w-4" /> Assign
                      </Button>
                    )}
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </Card>
      )}
      <PaginationBar page={data} onChange={setPage} />

      <Dialog open={!!assigning} onOpenChange={o => { if (!o) { setAssigning(null); setDriverId(""); } }}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Assign driver</DialogTitle>
            <DialogDescription>
              Order <span className="font-mono">{assigning?.id.slice(0, 8)}…</span> to {assigning?.restaurantName}
            </DialogDescription>
          </DialogHeader>
          <div className="space-y-2">
            <Label>Driver ID (UUID)</Label>
            <Input value={driverId} onChange={e => setDriverId(e.target.value)} placeholder="00000000-0000-0000-0000-000000000000" />
          </div>
          <DialogFooter>
            <Button variant="outline" onClick={() => setAssigning(null)}>Cancel</Button>
            <Button
              disabled={!driverId || assign.isPending}
              onClick={() => assigning && assign.mutate({ orderId: assigning.id, driverId })}
            >
              {assign.isPending ? "Assigning…" : "Assign"}
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </div>
  );
}
