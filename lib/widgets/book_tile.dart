import 'package:flutter/material.dart';

import '../models/book_model.dart';

class BookTile extends StatelessWidget {
  final BookModel book;
  final VoidCallback onToggleRead;
  final ValueChanged<int> onRatingChanged;

  const BookTile({
    super.key,
    required this.book,
    required this.onToggleRead,
    required this.onRatingChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  book.read ? Icons.menu_book : Icons.book_outlined,
                  color: book.read
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outline,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '${book.author} · ${book.year}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        '${book.pages} páginas',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (int i = 1; i <= 5; i++)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: Icon(
                      i <= book.rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                    ),
                    onPressed: () => onRatingChanged(i),
                  ),
                const Spacer(),
                TextButton.icon(
                  onPressed: onToggleRead,
                  icon: Icon(
                    book.read ? Icons.check_circle : Icons.circle_outlined,
                  ),
                  label: Text(book.read ? 'Leído' : 'Sin leer'),
                ),
              ],
            ),
            Text(
              book.pendingSync ? 'Sincronización pendiente' : 'Sincronizado',
              style: TextStyle(
                fontSize: 11,
                color: book.pendingSync
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
