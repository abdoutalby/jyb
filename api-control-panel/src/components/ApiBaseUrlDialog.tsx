import { useEffect, useState } from "react";
import { Settings2, Server } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import {
  Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle, DialogTrigger,
} from "@/components/ui/dialog";
import { getBaseUrl, setBaseUrl } from "@/lib/api-client";
import { toast } from "sonner";

export function ApiBaseUrlDialog() {
  const [open, setOpen] = useState(false);
  const [value, setValue] = useState("");
  useEffect(() => { if (open) setValue(getBaseUrl()); }, [open]);

  return (
    <Dialog open={open} onOpenChange={setOpen}>
      <DialogTrigger asChild>
        <Button variant="ghost" size="sm" className="gap-2">
          <Server className="h-4 w-4" />
          <span className="hidden sm:inline text-xs font-mono text-muted-foreground">
            {getBaseUrl()}
          </span>
          <Settings2 className="h-3.5 w-3.5" />
        </Button>
      </DialogTrigger>
      <DialogContent>
        <DialogHeader>
          <DialogTitle>API base URL</DialogTitle>
          <DialogDescription>
            JYB Food Delivery API endpoint. Defaults to <code>http://localhost:8080</code>.
          </DialogDescription>
        </DialogHeader>
        <div className="space-y-2">
          <Label htmlFor="base-url">Base URL</Label>
          <Input id="base-url" value={value} onChange={e => setValue(e.target.value)} placeholder="http://localhost:8080" />
        </div>
        <DialogFooter>
          <Button variant="outline" onClick={() => setOpen(false)}>Cancel</Button>
          <Button
            onClick={() => {
              setBaseUrl(value || "http://localhost:8080");
              toast.success("API base URL updated");
              setOpen(false);
              window.location.reload();
            }}
          >
            Save & reload
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
