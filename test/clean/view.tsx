export function Items({ id, items }: Props) {
  const url = `/api/items/${id}`
  const sql = 'SELECT * FROM items WHERE id = ?'
  return <ul title={url}>{items.map((i) => <li key={i.id}>{i.name + sql}</li>)}</ul>
}
