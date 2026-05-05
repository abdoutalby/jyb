import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { Badge } from "@/components/ui/badge";
import {
  Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle, DialogTrigger,
} from "@/components/ui/dialog";
import { restaurantsApi } from "@/lib/api";
import { useAuth } from "@/contexts/AuthContext";
import { useActiveRestaurantId } from "@/lib/active-restaurant";
import { PageHeader } from "@/components/PageHeader";
import { ErrorState, LoadingState, EmptyState } from "@/components/States";
import { toast } from "sonner";
import type { CreateRestaurantRequest, RestaurantDTO } from "@/lib/api-types";
import { CheckCircle2, ImageIcon, Power, PlusCircle } from "lucide-react";

const EMPTY: CreateRestaurantRequest = {
  name: "", description: "", cuisineType: "", address: "", city: "",
  latitude: undefined, longitude: undefined, openingHours: "",
};

export default function OwnerRestaurants() {
  const qc = useQueryClient();
  const { user } = useAuth();
  const [activeId, setActive] = useActiveRestaurantId();
  const [createOpen, setCreateOpen] = useState(false);
  const [editing, setEditing] = useState<RestaurantDTO | null>(null);
  const [form, setForm] = useState<CreateRestaurantRequest>(EMPTY);

  // Public listing — filter to ones owned by current user (matched by ownerEmail)
  const { data, isLoading, error, refetch } = useQuery({
    queryKey: ["owner", "restaurants", user?.email],
    queryFn: () => restaurantsApi.browse({ size: 100 }),
    select: (page) => page.content.filter(r => !user?.email || r.ownerEmail === user.email),
  });

  // Detailed entry of the manually-entered active restaurant (in case it's unverified and not in browse)
  const { data: activeDetail } = useQuery({
    queryKey: ["restaurant", activeId],
    queryFn: () => restaurantsApi.get(activeId!),
    enabled: !!activeId && !data?.some(r => r.id === activeId),
  });

  const create = useMutation({
    mutationFn: (b: CreateRestaurantRequest) => restaurantsApi.create(b),
    onSuccess: (r) => {
      toast.success("Restaurant created — pending admin verification");
      setActive(r.id);
      setCreateOpen(false);
      setForm(EMPTY);
      qc.invalidateQueries({ queryKey: ["owner", "restaurants"] });
    },
    onError: (e: Error) => toast.error(e.message),
  });

  const update = useMutation({
    mutationFn: ({ id, body }: { id: string; body: CreateRestaurantRequest }) => restaurantsApi.update(id, body),
    onSuccess: () => {
      toast.success("Restaurant updated");
      setEditing(null);
      qc.invalidateQueries({ queryKey: ["owner", "restaurants"] });
      qc.invalidateQueries({ queryKey: ["restaurant"] });
    },
    onError: (e: Error) => toast.error(e.message),
  });

const toggleOpen = useMutation({
  mutationFn: ({ id, isOpen }: { id: string; isOpen: boolean }) =>
    restaurantsApi.toggleOpen(id, isOpen),
  onSuccess: () => {
    toast.success("Open status updated");
    qc.invalidateQueries({ queryKey: ["owner", "restaurants"] });
  },
  onError: (e: Error) => toast.error(e.message),
});

  const upload = useMutation({
    mutationFn: ({ id, file, kind }: { id: string; file: File; kind: "logo" | "cover" }) =>
      kind === "logo" ? restaurantsApi.uploadLogo(id, file) : restaurantsApi.uploadCover(id, file),
    onSuccess: (_, vars) => {
      toast.success(`${vars.kind === "logo" ? "Logo" : "Cover"} uploaded`);
      qc.invalidateQueries({ queryKey: ["owner", "restaurants"] });
    },
    onError: (e: Error) => toast.error(e.message),
  });

  const startEdit = (r: RestaurantDTO) => {
    setEditing(r);
    setForm({
      name: r.name, description: r.description, cuisineType: r.cuisineType,
      address: r.address, city: r.city, latitude: r.latitude, longitude: r.longitude,
      openingHours: r.openingHours,
    });
  };

  const list = [
    ...(data ?? []),
    ...(activeDetail && !data?.some(r => r.id === activeDetail.id) ? [activeDetail] : []),
  ];

  return (
    <div>
      <PageHeader
        title="My Restaurants"
        description="Manage your restaurant profiles"
        actions={
          <Dialog open={createOpen} onOpenChange={setCreateOpen}>
            <DialogTrigger asChild>
              <Button onClick={() => setForm(EMPTY)}><PlusCircle className="mr-2 h-4 w-4" /> New restaurant</Button>
            </DialogTrigger>
            <RestaurantFormDialog
              title="Create restaurant"
              form={form}
              setForm={setForm}
              onSubmit={() => create.mutate(form)}
              submitting={create.isPending}
            />
          </Dialog>
        }
      />

      {isLoading && <LoadingState />}
      {error && <ErrorState error={error} onRetry={() => refetch()} />}
      {!isLoading && list.length === 0 && (
        <EmptyState
          title="No restaurants yet"
          description='Click "New restaurant" to create your first one. After creation, an admin must verify it before it appears publicly.'
        />
      )}

      <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-3">
        {list.map(r => {
          const active = r.id === activeId;
          return (
            <Card key={r.id} className={`shadow-soft transition ${active ? "border-primary ring-1 ring-primary/30" : ""}`}>
              {r.coverImageUrl && (
                <div className="h-32 overflow-hidden rounded-t-lg bg-muted">
                  <img src={r.coverImageUrl} alt="" className="h-full w-full object-cover" />
                </div>
              )}
              <CardHeader>
                <div className="flex items-start justify-between gap-3">
                  <div className="flex items-center gap-3">
                    <div className="flex h-12 w-12 items-center justify-center overflow-hidden rounded-lg bg-muted">
                      {r.logoUrl
                        ? <img src={r.logoUrl} alt="" className="h-full w-full object-cover" />
                        : <ImageIcon className="h-5 w-5 text-muted-foreground" />}
                    </div>
                    <div>
                      <CardTitle className="text-base">{r.name}</CardTitle>
                      <CardDescription>{r.cuisineType ?? "—"} · {r.city}</CardDescription>
                    </div>
                  </div>
                  {active && <Badge className="bg-primary text-primary-foreground">Active</Badge>}
                </div>
              </CardHeader>
              <CardContent className="space-y-3">
                <div className="flex flex-wrap gap-1">
                  {r.isVerified
                    ? <Badge variant="outline" className="border-success/30 bg-success/10 text-success"><CheckCircle2 className="mr-1 h-3 w-3" />Verified</Badge>
                    : <Badge variant="outline" className="border-warning/30 bg-warning/10 text-warning">Pending</Badge>}
                  {r.isOpen
                    ? <Badge variant="outline" className="border-primary/30 bg-primary/10 text-primary">Open</Badge>
                    : <Badge variant="outline">Closed</Badge>}
                </div>
                <div className="flex flex-wrap gap-2">
                  <Button size="sm" variant={active ? "secondary" : "default"} onClick={() => setActive(r.id)}>
                    {active ? "Active" : "Set active"}
                  </Button>
                  <Button size="sm" variant="outline" onClick={() => startEdit(r)}>Edit</Button>
                  <Button size="sm" variant="outline"onClick={() => toggleOpen.mutate({ id: r.id, isOpen: !r.isOpen })}>
                    <Power className="mr-1 h-3 w-3" /> {r.isOpen ? "Close" : "Open"}
                  </Button>
                  <FileButton label="Logo" onPick={f => upload.mutate({ id: r.id, file: f, kind: "logo" })} />
                  <FileButton label="Cover" onPick={f => upload.mutate({ id: r.id, file: f, kind: "cover" })} />
                </div>
              </CardContent>
            </Card>
          );
        })}
      </div>

      <Dialog open={!!editing} onOpenChange={o => { if (!o) setEditing(null); }}>
        <RestaurantFormDialog
          title="Edit restaurant"
          form={form}
          setForm={setForm}
          onSubmit={() => editing && update.mutate({ id: editing.id, body: form })}
          submitting={update.isPending}
        />
      </Dialog>

      <Card className="mt-8 shadow-soft">
        <CardHeader>
          <CardTitle className="text-base">Manage by ID</CardTitle>
          <CardDescription>Don't see your restaurant? Paste its ID to set it active.</CardDescription>
        </CardHeader>
        <CardContent>
          <ManualSelector onPick={setActive} current={activeId} />
        </CardContent>
      </Card>
    </div>
  );
}

function ManualSelector({ current, onPick }: { current: string | null; onPick: (id: string) => void }) {
  const [v, setV] = useState(current ?? "");
  return (
    <div className="flex gap-2">
      <Input value={v} onChange={e => setV(e.target.value)} placeholder="Restaurant UUID" />
      <Button variant="outline" disabled={!v} onClick={() => { onPick(v); toast.success("Active restaurant set"); }}>
        Set active
      </Button>
    </div>
  );
}

function FileButton({ label, onPick }: { label: string; onPick: (f: File) => void }) {
  return (
    <label className="inline-flex cursor-pointer items-center rounded-md border border-input bg-background px-3 py-1.5 text-xs font-medium hover:bg-accent">
      {label}
      <input
        type="file" accept="image/*" className="hidden"
        onChange={e => { const f = e.target.files?.[0]; if (f) onPick(f); e.currentTarget.value = ""; }}
      />
    </label>
  );
}

function RestaurantFormDialog({
  title, form, setForm, onSubmit, submitting,
}: {
  title: string;
  form: CreateRestaurantRequest;
  setForm: (f: CreateRestaurantRequest) => void;
  onSubmit: () => void;
  submitting: boolean;
}) {
  const upd = (p: Partial<CreateRestaurantRequest>) => setForm({ ...form, ...p });
  return (
    <DialogContent className="max-w-2xl">
      <DialogHeader>
        <DialogTitle>{title}</DialogTitle>
        <DialogDescription>Fill out your restaurant details.</DialogDescription>
      </DialogHeader>
      <form
        onSubmit={e => { e.preventDefault(); onSubmit(); }}
        className="grid gap-4 sm:grid-cols-2"
      >
        <div className="space-y-2 sm:col-span-2">
          <Label>Name *</Label>
          <Input required value={form.name} onChange={e => upd({ name: e.target.value })} />
        </div>
        <div className="space-y-2 sm:col-span-2">
          <Label>Description</Label>
          <Textarea rows={3} value={form.description ?? ""} onChange={e => upd({ description: e.target.value })} />
        </div>
        <div className="space-y-2">
          <Label>Cuisine type</Label>
          <Input value={form.cuisineType ?? ""} onChange={e => upd({ cuisineType: e.target.value })} placeholder="Italian, Sushi…" />
        </div>
        <div className="space-y-2">
          <Label>Opening hours</Label>
          <Input value={form.openingHours ?? ""} onChange={e => upd({ openingHours: e.target.value })} placeholder="Mon–Sun 10:00–23:00" />
        </div>
        <div className="space-y-2 sm:col-span-2">
          <Label>Address *</Label>
          <Input required value={form.address} onChange={e => upd({ address: e.target.value })} />
        </div>
        <div className="space-y-2">
          <Label>City *</Label>
          <Input required value={form.city} onChange={e => upd({ city: e.target.value })} />
        </div>
        <div className="grid grid-cols-2 gap-2 sm:col-span-1">
          <div className="space-y-2">
            <Label>Latitude</Label>
            <Input type="number" step="any" value={form.latitude ?? ""} onChange={e => upd({ latitude: e.target.value ? Number(e.target.value) : undefined })} />
          </div>
          <div className="space-y-2">
            <Label>Longitude</Label>
            <Input type="number" step="any" value={form.longitude ?? ""} onChange={e => upd({ longitude: e.target.value ? Number(e.target.value) : undefined })} />
          </div>
        </div>
        <DialogFooter className="sm:col-span-2">
          <Button type="submit" disabled={submitting}>{submitting ? "Saving…" : "Save"}</Button>
        </DialogFooter>
      </form>
    </DialogContent>
  );
}
