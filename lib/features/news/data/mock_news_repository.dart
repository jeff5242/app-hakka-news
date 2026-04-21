import '../../../core/models/paginated_result.dart';
import '../domain/news_article.dart';
import '../domain/news_category.dart';
import 'news_repository.dart';

/// Mock implementation with fake data for development.
class MockNewsRepository implements NewsRepository {
  static const _categories = [
    NewsCategory(id: 0, name: '最新', slug: 'latest', count: 50),
    NewsCategory(id: 1, name: '客庄', slug: 'hakka-village', count: 20),
    NewsCategory(id: 2, name: '政治', slug: 'politics', count: 15),
    NewsCategory(id: 3, name: '生活', slug: 'life', count: 25),
    NewsCategory(id: 4, name: '科技', slug: 'tech', count: 10),
    NewsCategory(id: 5, name: '國際', slug: 'international', count: 8),
    NewsCategory(id: 6, name: '美食', slug: 'food', count: 12),
  ];

  List<NewsArticle> _generateArticles(int count, {int? categoryId}) {
    return List.generate(count, (i) {
      final catIndex = categoryId ?? (i % (_categories.length - 1)) + 1;
      final cat = _categories[catIndex];
      return NewsArticle(
        id: i + 1,
        title: _mockTitles[i % _mockTitles.length],
        content: '<p>${_mockContents[i % _mockContents.length]}</p>',
        excerpt: _mockContents[i % _mockContents.length],
        publishedAt: DateTime.now().subtract(Duration(hours: i * 2 + 1)),
        modifiedAt: DateTime.now().subtract(Duration(hours: i * 2)),
        authorId: 1,
        authorName: '客新聞記者',
        thumbnailUrl: 'https://picsum.photos/seed/hakka$i/600/400',
        categoryIds: [cat.id],
        categoryNames: [cat.name],
        tagIds: const [],
        webUrl: 'https://hakkanews.tw/post/${i + 1}',
        isSticky: i < 3,
      );
    });
  }

  @override
  Future<PaginatedResult<NewsArticle>> getNewsList({
    int page = 1,
    int perPage = 10,
    int? categoryId,
    String? search,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    var all = _generateArticles(50, categoryId: categoryId);

    if (search != null && search.isNotEmpty) {
      all = all.where((a) => a.title.contains(search)).toList();
    }

    final totalItems = all.length;
    final totalPages = (totalItems / perPage).ceil();
    final start = (page - 1) * perPage;
    final end = start + perPage > totalItems ? totalItems : start + perPage;
    final items = start < totalItems ? all.sublist(start, end) : <NewsArticle>[];

    return PaginatedResult(
      items: items,
      totalItems: totalItems,
      totalPages: totalPages,
      currentPage: page,
    );
  }

  @override
  Future<NewsArticle> getNewsDetail(int id) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final articles = _generateArticles(50);
    return articles.firstWhere(
      (a) => a.id == id,
      orElse: () => articles.first,
    );
  }

  @override
  Future<List<NewsCategory>> getCategories() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return _categories;
  }

  @override
  Future<List<NewsArticle>> getStickyPosts() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _generateArticles(3);
  }

  @override
  Future<PaginatedResult<NewsArticle>> getVideoArticles({
    int page = 1,
    int perPage = 10,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final all = _generateVideoArticles(12);
    final totalItems = all.length;
    final totalPages = (totalItems / perPage).ceil();
    final start = (page - 1) * perPage;
    final end = start + perPage > totalItems ? totalItems : start + perPage;
    final items = start < totalItems ? all.sublist(start, end) : <NewsArticle>[];

    return PaginatedResult(
      items: items,
      totalItems: totalItems,
      totalPages: totalPages,
      currentPage: page,
    );
  }

  List<NewsArticle> _generateVideoArticles(int count) {
    return List.generate(count, (i) {
      final catIndex = (i % (_categories.length - 1)) + 1;
      final cat = _categories[catIndex];
      return NewsArticle(
        id: 1000 + i,
        title: _mockVideoTitles[i % _mockVideoTitles.length],
        content: '<p>${_mockContents[i % _mockContents.length]}</p>'
            '<iframe src="https://www.youtube.com/embed/dQw4w9WgXcQ"></iframe>',
        excerpt: _mockContents[i % _mockContents.length],
        publishedAt: DateTime.now().subtract(Duration(days: i)),
        modifiedAt: DateTime.now().subtract(Duration(days: i)),
        authorId: 1,
        authorName: '客新聞影音',
        thumbnailUrl: 'https://picsum.photos/seed/video$i/640/360',
        categoryIds: [cat.id],
        categoryNames: [cat.name],
        tagIds: const [],
        webUrl: 'https://hakkanews.tw/video/${1000 + i}',
        videoUrl: 'https://www.youtube.com/embed/dQw4w9WgXcQ',
        format: 'video',
      );
    });
  }

  static const _mockVideoTitles = [
    '【影音】客家小炒爭霸賽精彩回顧 冠軍廚藝大公開',
    '【影音】AI客語教學系統示範 — 跟著AI說客話',
    '【影音】2024桐花祭開幕式 千人齊聚三線藝術季',
    '【影音】客家花布時裝秀 巴黎時裝週台灣之光',
    '【影音】龍潭大池改造紀錄片 水岸客庄新風貌',
    '【影音】客語童謠教唱 — 阿婆教你唱山歌',
    '【影音】六堆運動會精華 傳統技藝競技大匯演',
    '【影音】美濃紙傘製作 百年工藝傳承紀實',
    '【影音】北埔老街巡禮 舊時光裡的客家味',
    '【影音】義民祭典全紀錄 信仰與文化的交融',
    '【影音】客家八音演奏 傳統與創新的碰撞',
    '【影音】內灣線鐵道之旅 穿越客庄的時光列車',
  ];

  static const _mockTitles = [
    '2024客家小炒全國爭霸賽 總冠軍出爐！傳統風味結合創新振盪擺盤...',
    'AI科技融入客語教學！全新「AI觀音」系統上線，精準辨識發音、...',
    '新竹縣桐花祭18日登場 串聯5鄉鎮 推薦在春日小旅行',
    '竹市壯壯卡4/20上路 2到12歲孩童 免費領鮮奶或豆漿',
    '美伊戰況一次看！開戰45天 美國15軍艦封鎖伊朗港口',
    '板條控快衝！屏東好客米食節串聯六堆10名店 集點抽大同電鍋',
    '鼓勵民眾認養犬貓 新竹縣補助每隻最高3000元',
    '台積電價2100元新天價 台股觸37000點',
    '客家花布走進國際時裝週 台灣設計師驚艷巴黎',
    '桃園龍潭大池改造完工 打造客庄水岸新地標',
  ];

  static const _mockContents = [
    '【生活中心/新竹報導】為因應學齡前孩童營養成長，新竹市政府推動「壯壯卡」政策。針對2至12歲孩童免費領取新鮮牛奶或豆漿。',
    '【科技/台北報導】由國立陽明交通大學團隊開發的AI客語辨識系統正式上線，透過深度學習技術精準辨識四縣腔與海陸腔。',
    '【客庄/新竹報導】一年一度的新竹縣桐花祭即將於4月18日盛大登場，今年串聯關西、新埔、芎林、橫山、峨眉等五鄉鎮。',
    '【國際/綜合報導】美伊衝突持續升溫，美軍已部署15艘軍艦封鎖波斯灣，伊朗方面則宣布進入最高戰備狀態。',
    '【美食/屏東報導】屏東縣政府舉辦好客米食節活動，串聯六堆地區10間知名板條店，推出集點換好禮活動。',
  ];
}
