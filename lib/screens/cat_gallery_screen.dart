// lib/screens/cat_gallery_screen.dart
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:photo_manager/photo_manager.dart';
import '../services/cat_api_service.dart';
import '../models/cat_model.dart';
import '../widgets/cat_image_card.dart';

class CatGalleryScreen extends StatefulWidget {
  const CatGalleryScreen({Key? key}) : super(key: key);

  @override
  State<CatGalleryScreen> createState() => _CatGalleryScreenState();
}  

class _CatGalleryScreenState extends State<CatGalleryScreen> {
  final CatApiService _catApiService = CatApiService();
  List<CatImage> _cats = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String _errorMessage = '';
  int _loadCount = 0;
  final int _pageSize = 20;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadCats();
  }

  Future<void> _loadCats() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _loadCount = 0;
      _hasMore = true;
    });

    try {
      final cats = await _catApiService.getRandomCats(limit: _pageSize);
      setState(() {
        _cats = cats;
        _loadCount = 1;
        _hasMore = true;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
      _showErrorSnackBar('Failed to load cats: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMoreCats() async {
    if (_isLoadingMore || !_hasMore) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final moreCats = await _catApiService.getRandomCats(limit: _pageSize);
      
      setState(() {
        if (moreCats.isNotEmpty) {
          _cats.addAll(moreCats);
          _loadCount++;
          
          if (_loadCount >= 5) {
            _hasMore = false;
          }
        } else {
          _hasMore = false;
        }
      });
    } catch (e) {
      _showErrorSnackBar('Failed to load more cats: $e');
    } finally {
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  // ✅ COMPLETE WORKING DOWNLOAD METHOD
Future<void> _downloadImage(String imageUrl) async {
  try {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('📥 Saving to gallery...'),
        backgroundColor: Colors.blue,
      ),
    );

    // Download the image
    var response = await http.get(Uri.parse(imageUrl));
    
    if (response.statusCode == 200) {
      // Request permission
      final PermissionState permission = await PhotoManager.requestPermissionExtend();
      if (!permission.hasAccess) {
        throw Exception('Please grant photo library permission in settings');
      }
      
      // Get image bytes
      Uint8List bytes = response.bodyBytes;
      String filename = "TOM_Cat_${DateTime.now().millisecondsSinceEpoch}.jpg";
      
      // ✅ USE THIS - It's the correct method
      final AssetEntity? entity = await PhotoManager.editor.saveImage(
        bytes,
        filename: filename, // Required parameter
      );
      
      if (entity != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Image saved to gallery!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
        print('✅ Image saved to gallery! File: $filename');
      } else {
        throw Exception('Gallery save failed - returned null');
      }
      
    } else {
      throw Exception('Download failed: ${response.statusCode}');
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('❌ Failed'),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
    print('Download error: $e');
  }
}

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showFullScreenImage(int startIndex) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => FullScreenGallery(
          cats: _cats,
          initialIndex: startIndex,
          onDownload: _downloadImage,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          'TOM',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadCats,
            tooltip: 'Refresh Cats',
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: _loadCats,
        child: const Icon(Icons.pets),
        tooltip: 'Load More Cats',
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _cats.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (_errorMessage.isNotEmpty && _cats.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Error: $_errorMessage',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadCats,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification scrollInfo) {
        if (scrollInfo is ScrollEndNotification &&
            scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent &&
            _hasMore &&
            !_isLoadingMore) {
          _loadMoreCats();
        }
        return false;
      },
      child: Column(
        children: [
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 4,
                mainAxisSpacing: 4,
                childAspectRatio: 0.9,
              ),
              itemCount: _cats.length + (_isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _cats.length) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                }
                
                final cat = _cats[index];
                return CatImageCard(
                  catImage: cat,
                  onImageTap: () => _showFullScreenImage(index),
                );
              },
            ),
          ),
          
          if (_isLoadingMore)
            Container(
              padding: const EdgeInsets.all(16),
              child: const CircularProgressIndicator(color: Colors.white),
            ),
            
          if (!_hasMore && _cats.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    '🎉 You\'ve loaded lots of cats!',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _loadCats,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                    ),
                    child: const Text('Load More Anyway'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// Full-screen gallery
class FullScreenGallery extends StatefulWidget {
  final List<CatImage> cats;
  final int initialIndex;
  final Function(String) onDownload;

  const FullScreenGallery({
    Key? key,
    required this.cats,
    required this.initialIndex,
    required this.onDownload,
  }) : super(key: key);

  @override
  State<FullScreenGallery> createState() => _FullScreenGalleryState();
}

class _FullScreenGalleryState extends State<FullScreenGallery> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          '${_currentIndex + 1} / ${widget.cats.length}',
          style: const TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.download, size: 20),
            onPressed: () => widget.onDownload(widget.cats[_currentIndex].url),
            tooltip: 'Save to Gallery',
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.cats.length,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        itemBuilder: (context, index) {
          final cat = widget.cats[index];
          return InteractiveViewer(
            panEnabled: true,
            minScale: 0.5,
            maxScale: 4.0,
            child: Center(
              child: Image.network(
                cat.url,
                fit: BoxFit.contain,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                },
                errorBuilder: (context, error, stackTrace) => const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error, color: Colors.red, size: 50),
                      SizedBox(height: 8),
                      Text(
                        'Failed to load image',
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}