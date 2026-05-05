import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { Switch } from "@/components/ui/switch";
import { Badge } from "@/components/ui/badge";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import {
  Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle, DialogTrigger,
} from "@/components/ui/dialog";
import { menuApi } from "@/lib/api";
import { useActiveRestaurantId } from "@/lib/active-restaurant";
import { PageHeader } from "@/components/PageHeader";
import { ErrorState, LoadingState, EmptyState } from "@/components/States";
import { NoActiveRestaurant } from "@/components/NoActiveRestaurant";
import { toast } from "sonner";
import type { CreateCategoryRequest, CreateMenuItemRequest, MenuItemDTO } from "@/lib/api-types";
import { ImageIcon, Plus, Trash2 } from "lucide-react";

const EMPTY_ITEM: CreateMenuItemRequest = {
  categoryId: 0, name: "", description: "", price: 0, preparationTimeMinutes: undefined,
};

function fmtMoney(n: number) { return `$${n.toFixed(2)}`; }

export default function OwnerMenu() {
  const qc = useQueryClient();
  const [activeId] = useActiveRestaurantId();

  const [catOpen, setCatOpen] = useState(false);
  const [catForm, setCatForm] = useState<Omit<CreateCategoryRequest, "restaurantId">>({ name: "", description: "", displayOrder: 0 });

  const [itemOpen, setItemOpen] = useState(false);
  const [itemForm, setItemForm] = useState<CreateMenuItemRequest>(EMPTY_ITEM);
  const [editing, setEditing] = useState<MenuItemDTO | null>(null);

  const { data, isLoading, error, refetch } = useQuery({
    queryKey: ["menu", activeId],
    queryFn: () => menuApi.getMenu(activeId!),
    enabled: !!activeId,
  });

  const createCategory = useMutation({
    mutationFn: (b: CreateCategoryRequest) => menuApi.createCategory(b),
    onSuccess: () => { toast.success("Category created"); setCatOpen(false); setCatForm({ name: "", description: "", displayOrder: 0 }); qc.invalidateQueries({ queryKey: ["menu"] }); },
    onError: (e: Error) => toast.error(e.message),
  });
  const deleteCategory = useMutation({
    mutationFn: (id: number) => menuApi.deleteCategory(id),
    onSuccess: () => { toast.success("Category deleted"); qc.invalidateQueries({ queryKey: ["menu"] }); },
    onError: (e: Error) => toast.error(e.message),
  });

  const createItem = useMutation({
    mutationFn: (b: CreateMenuItemRequest) => menuApi.createItem(b),
    onSuccess: () => { toast.success("Item added"); setItemOpen(false); setItemForm(EMPTY_ITEM); qc.invalidateQueries({ queryKey: ["menu"] }); },
    onError: (e: Error) => toast.error(e.message),
  });
  const updateItem = useMutation({
    mutationFn: ({ id, body }: { id: string; body: CreateMenuItemRequest }) => menuApi.updateItem(id, body),
    onSuccess: () => { toast.success("Item updated"); setEditing(null); qc.invalidateQueries({ queryKey: ["menu"] }); },
    onError: (e: Error) => toast.error(e.message),
  });
  const deleteItem = useMutation({
    mutationFn: (id: string) => menuApi.deleteItem(id),
    onSuccess: () => { toast.success("Item deleted"); qc.invalidateQueries({ queryKey: ["menu"] }); },
    onError: (e: Error) => toast.error(e.message),
  });
  const toggleAvail = useMutation({
    mutationFn: (id: string) => menuApi.toggleAvailability(id),
    onSuccess: () => qc.invalidateQueries({ queryKey: ["menu"] }),
    onError: (e: Error) => toast.error(e.message),
  });
  const uploadImg = useMutation({
    mutationFn: ({ id, file }: { id: string; file: File }) => menuApi.uploadItemImage(id, file),
    onSuccess: () => { toast.success("Image uploaded"); qc.invalidateQueries({ queryKey: ["menu"] }); },
    onError: (e: Error) => toast.error(e.message),
  });

  if (!activeId) return (<><PageHeader title="Menu" /><NoActiveRestaurant /></>);

  const startEditItem = (it: MenuItemDTO) => {
    setEditing(it);
    setItemForm({
      categoryId: it.categoryId, name: it.name, description: it.description,
      price: it.price, preparationTimeMinutes: it.preparationTimeMinutes,
    });
  };

  const allCategories = data ?? [];

  return (
    <div>
      <PageHeader
        title="Menu"
        description="Categories and items for your active restaurant"
        actions={
          <div className="flex gap-2">
            <Dialog open={catOpen} onOpenChange={setCatOpen}>
              <DialogTrigger asChild><Button variant="outline"><Plus className="mr-2 h-4 w-4" />Category</Button></DialogTrigger>
              <DialogContent>
                <DialogHeader>
                  <DialogTitle>New category</DialogTitle>
                  <DialogDescription>Group menu items under a category.</DialogDescription>
                </DialogHeader>
                <form
                  className="space-y-4"
                  onSubmit={e => { e.preventDefault(); createCategory.mutate({ ...catForm, restaurantId: activeId }); }}
                >
                  <div className="space-y-2">
                    <Label>Name *</Label>
                    <Input required value={catForm.name} onChange={e => setCatForm({ ...catForm, name: e.target.value })} />
                  </div>
                  <div className="space-y-2">
                    <Label>Description</Label>
                    <Input value={catForm.description ?? ""} onChange={e => setCatForm({ ...catForm, description: e.target.value })} />
                  </div>
                  <div className="space-y-2">
                    <Label>Display order</Label>
                    <Input type="number" value={catForm.displayOrder ?? 0}
                      onChange={e => setCatForm({ ...catForm, displayOrder: Number(e.target.value) })} />
                  </div>
                  <DialogFooter>
                    <Button type="submit" disabled={createCategory.isPending}>
                      {createCategory.isPending ? "Saving…" : "Create"}
                    </Button>
                  </DialogFooter>
                </form>
              </DialogContent>
            </Dialog>

            <Dialog open={itemOpen} onOpenChange={o => { setItemOpen(o); if (!o) setItemForm(EMPTY_ITEM); }}>
              <DialogTrigger asChild>
                <Button disabled={allCategories.length === 0}><Plus className="mr-2 h-4 w-4" />Item</Button>
              </DialogTrigger>
              <ItemFormDialog
                title="New item" categories={allCategories.map(c => ({ id: c.categoryId, name: c.categoryName }))}
                form={itemForm} setForm={setItemForm}
                onSubmit={() => createItem.mutate(itemForm)} submitting={createItem.isPending}
              />
            </Dialog>
          </div>
        }
      />

      {isLoading && <LoadingState />}
      {error && <ErrorState error={error} onRetry={() => refetch()} />}
      {data && data.length === 0 && (
        <EmptyState title="No categories yet" description='Create a category, then add items to it.' />
      )}

      <div className="space-y-6">
        {(data ?? []).sort((a, b) => (a.displayOrder ?? 0) - (b.displayOrder ?? 0)).map(cat => (
          <Card key={cat.categoryId} className="shadow-soft">
            <CardHeader className="flex flex-row items-center justify-between space-y-0">
              <div>
                <CardTitle className="text-lg">{cat.categoryName}</CardTitle>
                {cat.categoryDescription && <p className="text-sm text-muted-foreground">{cat.categoryDescription}</p>}
              </div>
              <Button variant="ghost" size="sm" className="text-destructive hover:text-destructive"
                onClick={() => { if (confirm("Delete this category?")) deleteCategory.mutate(cat.categoryId); }}>
                <Trash2 className="h-4 w-4" />
              </Button>
            </CardHeader>
            <CardContent>
              {cat.items.length === 0
                ? <p className="text-sm text-muted-foreground">No items in this category.</p>
                : (
                  <div className="grid gap-3 md:grid-cols-2 xl:grid-cols-3">
                    {cat.items.map(it => (
                      <div key={it.id} className="flex gap-3 rounded-lg border border-border p-3">
                        <div className="h-16 w-16 shrink-0 overflow-hidden rounded-md bg-muted">
                          {it.imageUrl
                            ? <img src={it.imageUrl} alt="" className="h-full w-full object-cover" />
                            : <div className="flex h-full w-full items-center justify-center"><ImageIcon className="h-5 w-5 text-muted-foreground" /></div>}
                        </div>
                        <div className="min-w-0 flex-1">
                          <div className="flex items-start justify-between gap-2">
                            <p className="truncate font-medium">{it.name}</p>
                            <span className="font-medium">{fmtMoney(it.price)}</span>
                          </div>
                          <p className="line-clamp-2 text-xs text-muted-foreground">{it.description}</p>
                          <div className="mt-2 flex flex-wrap items-center gap-2">
                            <Badge variant={it.isAvailable ? "outline" : "secondary"}
                              className={it.isAvailable ? "border-success/30 bg-success/10 text-success" : ""}>
                              {it.isAvailable ? "Available" : "Unavailable"}
                            </Badge>
                            <Switch checked={it.isAvailable} onCheckedChange={() => toggleAvail.mutate(it.id)} />
                            <Button size="sm" variant="ghost" onClick={() => startEditItem(it)}>Edit</Button>
                            <FileButton onPick={f => uploadImg.mutate({ id: it.id, file: f })}>Image</FileButton>
                            <Button size="sm" variant="ghost" className="text-destructive hover:text-destructive"
                              onClick={() => { if (confirm("Delete this item?")) deleteItem.mutate(it.id); }}>
                              <Trash2 className="h-4 w-4" />
                            </Button>
                          </div>
                        </div>
                      </div>
                    ))}
                  </div>
                )}
            </CardContent>
          </Card>
        ))}
      </div>

      <Dialog open={!!editing} onOpenChange={o => { if (!o) setEditing(null); }}>
        <ItemFormDialog
          title="Edit item"
          categories={allCategories.map(c => ({ id: c.categoryId, name: c.categoryName }))}
          form={itemForm} setForm={setItemForm}
          onSubmit={() => editing && updateItem.mutate({ id: editing.id, body: itemForm })}
          submitting={updateItem.isPending}
        />
      </Dialog>
    </div>
  );
}

function FileButton({ children, onPick }: { children: React.ReactNode; onPick: (f: File) => void }) {
  return (
    <label className="inline-flex cursor-pointer items-center rounded-md px-2 py-1 text-xs font-medium text-primary hover:underline">
      {children}
      <input type="file" accept="image/*" className="hidden"
        onChange={e => { const f = e.target.files?.[0]; if (f) onPick(f); e.currentTarget.value = ""; }} />
    </label>
  );
}

function ItemFormDialog({
  title, categories, form, setForm, onSubmit, submitting,
}: {
  title: string;
  categories: { id: number; name: string }[];
  form: CreateMenuItemRequest;
  setForm: (f: CreateMenuItemRequest) => void;
  onSubmit: () => void;
  submitting: boolean;
}) {
  const upd = (p: Partial<CreateMenuItemRequest>) => setForm({ ...form, ...p });
  return (
    <DialogContent>
      <DialogHeader>
        <DialogTitle>{title}</DialogTitle>
        <DialogDescription>Define the menu item details.</DialogDescription>
      </DialogHeader>
      <form className="space-y-4" onSubmit={e => { e.preventDefault(); onSubmit(); }}>
        <div className="space-y-2">
          <Label>Category *</Label>
          <Select value={form.categoryId ? String(form.categoryId) : ""} onValueChange={v => upd({ categoryId: Number(v) })}>
            <SelectTrigger><SelectValue placeholder="Select a category" /></SelectTrigger>
            <SelectContent>
              {categories.map(c => <SelectItem key={c.id} value={String(c.id)}>{c.name}</SelectItem>)}
            </SelectContent>
          </Select>
        </div>
        <div className="space-y-2">
          <Label>Name *</Label>
          <Input required value={form.name} onChange={e => upd({ name: e.target.value })} />
        </div>
        <div className="space-y-2">
          <Label>Description</Label>
          <Textarea rows={2} value={form.description ?? ""} onChange={e => upd({ description: e.target.value })} />
        </div>
        <div className="grid grid-cols-2 gap-3">
          <div className="space-y-2">
            <Label>Price *</Label>
            <Input type="number" step="0.01" min="0.01" required value={form.price || ""}
              onChange={e => upd({ price: Number(e.target.value) })} />
          </div>
          <div className="space-y-2">
            <Label>Prep (min)</Label>
            <Input type="number" min={0} value={form.preparationTimeMinutes ?? ""}
              onChange={e => upd({ preparationTimeMinutes: e.target.value ? Number(e.target.value) : undefined })} />
          </div>
        </div>
        <DialogFooter>
          <Button type="submit" disabled={submitting || !form.categoryId || !form.price || !form.name}>
            {submitting ? "Saving…" : "Save"}
          </Button>
        </DialogFooter>
      </form>
    </DialogContent>
  );
}
