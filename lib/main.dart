/// Jason Lin
/// CPSC 4150 - Solo 3
/// Professor Dan Wooster
/// Files: only `main.dart` and `services/dog_service.dart`
/// Main file for Dog CEO

import 'dart:io';
import 'package:flutter/material.dart';
import 'dog_service.dart';

void main() => runApp(const DoggoApp());

class DoggoApp extends StatelessWidget {
  const DoggoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Doggo Browser',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        visualDensity: VisualDensity.comfortable,
        // Modest type scaling for readability across ages
        textTheme: Typography.blackMountainView.copyWith(
          titleMedium: const TextStyle(fontSize: 18, height: 1.25),
          bodyMedium: const TextStyle(fontSize: 16, height: 1.25),
        ),
        iconTheme: const IconThemeData(size: 30),
      ),
      home: const DogGalleryScreen(),
    );
  }
}

/// UI Constants (easy to scan / tweak)
// Hardcoded how many images for the random set
const int kRandomGridCount = 10;
// Page padding
const double kEdge = 16;
// Space between control buttons
const double kGap = 12;

/// Main screen: breeds picker + images grid (or single hero image)
class DogGalleryScreen extends StatefulWidget {
  const DogGalleryScreen({super.key});
  @override
  State<DogGalleryScreen> createState() => _DogGalleryScreenState();
}

class _DogGalleryScreenState extends State<DogGalleryScreen> {
    final _svc = DogService();

    // Futures for data
    late Future<Map<String, List<String>>> _breedsFuture;
    Future<List<String>>? _imagesFuture;

    // Selections
    String? _selectedBreed;
    String? _selectedSubBreed;

    // Full-screen fetch overlay
    bool _fetchingImages = false;

    @override
    void initState() {
      super.initState();
      _breedsFuture = _svc.fetchBreeds();
      _fetchRandomSet(); // seed UI with a random set
    }

    //Data actions and error control
    void _retryBreeds() {
      setState(() => _breedsFuture = _svc.fetchBreeds());
    }

    Future<void> _fetchRandomSet() async {
      FocusScope.of(context).unfocus();
      setState(() {
        _fetchingImages = true;
      _imagesFuture = _svc.fetchRandomImages(kRandomGridCount);
    });
    try {
      await _imagesFuture;
    } finally {
      if (mounted) setState(() => _fetchingImages = false);
    }
  }

  Future<void> _fetchByBreed() async {
    if (_selectedBreed == null || _selectedBreed!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pick a breed first')),
      );
      return;
    }
    setState(() {
      _fetchingImages = true;
      _imagesFuture = _svc
          .fetchBreedRandomImage(_selectedBreed!, subBreed: _selectedSubBreed)
          .then((url) => [url]);
    });
    try {
      await _imagesFuture;
    } finally {
      if (mounted) setState(() => _fetchingImages = false);
    }
  }

  Future<void> _pullToRefresh() => _fetchRandomSet();

  // Helper functions
  String _prettyError(Object? e) {
    if (e is SocketException) return 'No internet connection';
    if (e is HttpException) return e.message;
    if (e is FormatException) return 'Unexpected data from server';
    return e?.toString() ?? 'Unknown error';
  }

  // Build
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doggo Browser'),
        actions: [
          IconButton(
            tooltip: 'Fetch Random Set',
            onPressed: _fetchRandomSet,
            icon: const Icon(Icons.refresh),
            iconSize: 32,
          ),
        ],
      ),
      body: FutureBuilder<Map<String, List<String>>>(
        future: _breedsFuture,
        builder: (context, breedsSnap) {
          if (breedsSnap.connectionState == ConnectionState.waiting) {
            return const _CenteredLoading(label: 'Loading breeds…');
          }
          if (breedsSnap.hasError) {
            return _CenteredError(
              message: 'Could not load breeds.\n${_prettyError(breedsSnap.error)}',
              onRetry: _retryBreeds,
            );
          }

          final breedsMap = breedsSnap.data!;
          final breeds = (breedsMap.keys.toList()..sort());
          final subBreeds = (_selectedBreed == null)
              ? const <String>[]
              : (breedsMap[_selectedBreed] ?? const <String>[]);

          return Stack(
            children: [
              Column(
                children: [
                  // --- Controls: big, simple, readable -----------------------
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kEdge, kEdge, kEdge, 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedBreed,
                            isExpanded: true,
                            iconSize: 32,
                            style: theme.textTheme.titleMedium,
                            hint: const Text('Select breed'),
                            items: breeds
                                .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                                .toList(),
                            onChanged: (v) => setState(() {
                              _selectedBreed = v;
                              _selectedSubBreed = null;
                            }),
                          ),
                        ),
                        const SizedBox(width: kGap),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedSubBreed,
                            isExpanded: true,
                            iconSize: 32,
                            style: theme.textTheme.titleMedium,
                            hint: const Text('Sub-breed (optional)'),
                            items: subBreeds
                                .map((sb) => DropdownMenuItem(value: sb, child: Text(sb)))
                                .toList(),
                            onChanged: (v) => setState(() => _selectedSubBreed = v),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kEdge, 4, kEdge, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _fetchByBreed,
                            icon: const Icon(Icons.search, size: 28),
                            label: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Text('Fetch Breed Image'),
                            ),
                          ),
                        ),
                        const SizedBox(width: kGap),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _fetchRandomSet,
                            icon: const Icon(Icons.shuffle, size: 28),
                            label: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Text('Random Set'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),

                  // --- Images area -------------------------------------------
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _pullToRefresh,
                      child: FutureBuilder<List<String>>(
                        future: _imagesFuture,
                        builder: (context, snap) {
                          if (snap.connectionState == ConnectionState.waiting) {
                            // Keep list scrollable so pull-to-refresh feels natural
                            return ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: const [SizedBox(height: 400)],
                            );
                          }
                          if (snap.hasError) {
                            return _CenteredError(
                              message:
                              'Could not fetch images.\n${_prettyError(snap.error)}',
                              onRetry: _fetchRandomSet,
                            );
                          }
                          final urls = snap.data ?? const <String>[];
                          if (urls.isEmpty) {
                            return _CenteredEmpty(
                              message:
                              'No images returned.\nTry another breed or tap “Random Set”.',
                              onRetry: _fetchRandomSet,
                            );
                          }

                          // 1 image -> big hero; otherwise adaptive grid
                          if (urls.length == 1) {
                            return ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(kEdge),
                                  child: _DogImageTile(urls.first, big: true),
                                ),
                              ],
                            );
                          }

                          final width = MediaQuery.of(context).size.width;
                          final columns = width >= 900 ? 4 : width >= 600 ? 3 : 2;

                          return GridView.builder(
                            padding: const EdgeInsets.all(kEdge),
                            physics: const AlwaysScrollableScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: columns,
                              mainAxisSpacing: kEdge,
                              crossAxisSpacing: kEdge,
                            ),
                            itemCount: urls.length,
                            itemBuilder: (_, i) => _DogImageTile(urls[i]),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),

              // --- Full-screen Loading Overlay -------------------------------
              if (_fetchingImages)
                Positioned.fill(
                  child: AbsorbPointer(
                    child: Container(
                      color: theme.colorScheme.surface.withOpacity(0.65),
                      alignment: Alignment.center,
                      child: Semantics(
                        label: 'Loading images',
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            CircularProgressIndicator(),
                            SizedBox(height: 12),
                            Text('Fetching images…'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Single dog image tile
class _DogImageTile extends StatelessWidget {
  final String url;
  final bool big;
  const _DogImageTile(this.url, {this.big = false});

  @override
  Widget build(BuildContext context) {
    // Rounded corners
    final radius = BorderRadius.circular(20);

    final img = Semantics(
      label: 'Dog image',
      child: ClipRRect(
        borderRadius: radius,
        child: Image.network(
          url,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
          loadingBuilder: (ctx, child, progress) {
            if (progress == null) return child;
            return const Center(child: CircularProgressIndicator());
          },
          errorBuilder: (ctx, err, stack) => Container(
            alignment: Alignment.center,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Failed to load image'),
            ),
          ),
        ),
      ),
    );

    if (big) {
      return AspectRatio(
        aspectRatio: 1,
        child: Material(
          elevation: 3,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: img,
        ),
      );
    }

    return Material(
      elevation: 2,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: AspectRatio(aspectRatio: 1, child: img),
    );
  }
}

// Spinner and error message
class _CenteredLoading extends StatelessWidget {
  final String label;
  const _CenteredLoading({required this.label});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        label: 'Loading indicator',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 12),
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _CenteredError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _CenteredError({required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 56, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 28),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Retry'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// If there are no pets to show this displays on the main screen
class _CenteredEmpty extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _CenteredEmpty({required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.pets, size: 56),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 28),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Try again'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
