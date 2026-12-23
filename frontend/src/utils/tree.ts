export type TreeNode<T> = T & {
  children?: TreeNode<T>[]
}

export function buildTree<T extends { parentId?: number }>(
  items: T[],
  idKey: keyof T,
  parentKey: keyof T = 'parentId' as keyof T
): TreeNode<T>[] {
  const map = new Map<number, TreeNode<T>>()
  const roots: TreeNode<T>[] = []

  for (const item of items) {
    const id = Number(item[idKey])
    map.set(id, { ...item, children: [] })
  }

  for (const item of items) {
    const id = Number(item[idKey])
    const pid = Number(item[parentKey] ?? 0)
    const node = map.get(id)
    if (!node) continue
    if (pid === 0 || !map.has(pid) || pid === id) {
      roots.push(node)
    } else {
      const parent = map.get(pid)
      parent?.children?.push(node)
    }
  }

  const pruneEmpty = (list: TreeNode<T>[]) => {
    for (const node of list) {
      if (node.children && node.children.length > 0) {
        pruneEmpty(node.children)
      } else {
        delete node.children
      }
    }
  }
  pruneEmpty(roots)
  return roots
}
