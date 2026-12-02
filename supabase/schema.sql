-- Ejecutar en Supabase > SQL Editor

create table products (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  name text not null,
  description text not null default '',
  price_cop integer not null check (price_cop >= 0),   -- pesos enteros
  stock integer not null default 0 check (stock >= 0),
  image_url text,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table orders (
  id uuid primary key default gen_random_uuid(),
  reference text unique not null,                       -- referencia enviada a Wompi
  status text not null default 'PENDING'
    check (status in ('PENDING','APPROVED','DECLINED','VOIDED','ERROR')),
  total_cop integer not null,
  customer_name text not null,
  customer_email text not null,
  customer_phone text not null,
  shipping_address jsonb not null,
  wompi_transaction_id text,
  stock_discounted boolean not null default false,      -- idempotencia del webhook
  created_at timestamptz not null default now()
);

create table order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references orders(id) on delete cascade,
  product_id uuid not null references products(id),
  quantity integer not null check (quantity > 0),
  unit_price_cop integer not null
);

-- Descuento de stock atómico: devuelve false si no alcanza
create or replace function discount_stock(p_product uuid, p_qty integer)
returns boolean language plpgsql as $$
begin
  update products set stock = stock - p_qty
   where id = p_product and stock >= p_qty;
  return found;
end $$;

-- Seguridad: el público solo lee productos activos; pedidos solo vía service role
alter table products enable row level security;
alter table orders enable row level security;
alter table order_items enable row level security;

create policy "lectura publica de productos"
  on products for select using (active = true);
