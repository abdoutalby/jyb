import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { adminApi } from "@/lib/api";
import { PageHeader } from "@/components/PageHeader";
import { ErrorState, LoadingState, EmptyState } from "@/components/States";
import { PaginationBar } from "@/components/PaginationBar";
import { toast } from "sonner";
import { CheckCircle2 } from "lucide-react";

export default function AdminRestaurants() {
  const qc = useQueryClient();
  const [page, setPage] = useState(0);

  const { data, isLoading, error, refetch } = useQuery({
    queryKey: ["admin", "restaurants", page],
    queryFn: () => adminApi.listRestaurants({ page, size: 20 }),
  });

  const verify = useMutation({
    mutationFn: (id: string) => adminApi.verifyRestaurant(id),
    onSuccess: () => { toast.success("Restaurant verified"); qc.invalidateQueries({ queryKey: ["admin", "restaurants"] }); },
    onError: (e: Error) => toast.error(e.message),
  });

  return (
    <div>
      <PageHeader title="Restaurants" description="Verify and oversee all restaurants" />
      {isLoading && <LoadingState />}
      {error && <ErrorState error={error} onRetry={() => refetch()} />}
      {data && data.empty && <EmptyState title="No restaurants" />}
      {data && !data.empty && (
        <Card className="shadow-soft">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Name</TableHead>
                <TableHead>Owner</TableHead>
                <TableHead>City</TableHead>
                <TableHead>Cuisine</TableHead>
                <TableHead>Status</TableHead>
                <TableHead className="text-right">Actions</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {data.content.map(r => (
                <TableRow key={r.id}>
                  <TableCell className="font-medium">{r.name}</TableCell>
                  <TableCell className="text-muted-foreground">{r.ownerEmail}</TableCell>
                  <TableCell>{r.city}</TableCell>
                  <TableCell>{r.cuisineType ?? "—"}</TableCell>
                  <TableCell>
                    <div className="flex flex-wrap gap-1">
                      {r.isVerified
                        ? <Badge variant="outline" className="border-success/30 bg-success/10 text-success">Verified</Badge>
                        : <Badge variant="outline" className="border-warning/30 bg-warning/10 text-warning">Pending</Badge>}
                      {r.isOpen
                        ? <Badge variant="outline" className="border-primary/30 bg-primary/10 text-primary">Open</Badge>
                        : <Badge variant="outline">Closed</Badge>}
                    </div>
                  </TableCell>
                  <TableCell className="text-right">
                    {!r.isVerified && (
                      <Button size="sm" variant="outline" disabled={verify.isPending}
                        onClick={() => verify.mutate(r.id)}>
                        <CheckCircle2 className="mr-1 h-4 w-4" /> Verify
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
    </div>
  );
}
