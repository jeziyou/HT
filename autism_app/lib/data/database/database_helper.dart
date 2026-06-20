import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../core/constants/app_constants.dart';

class DatabaseHelper {
  static DatabaseHelper? _instance;
  static Database? _database;

  DatabaseHelper._();

  factory DatabaseHelper() {
    _instance ??= DatabaseHelper._();
    return _instance!;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);

    return await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        birth_date TEXT NOT NULL,
        avatar_path TEXT,
        language_level INTEGER DEFAULT 1,
        social_level INTEGER DEFAULT 1,
        cognitive_level INTEGER DEFAULT 1,
        daily_limit_min INTEGER DEFAULT 30,
        pin_hash TEXT NOT NULL,
        sync_enabled INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE training_records (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        module TEXT NOT NULL,
        sub_module TEXT NOT NULL,
        content_id TEXT,
        difficulty INTEGER DEFAULT 1,
        score REAL DEFAULT 0,
        accuracy REAL DEFAULT 0,
        duration_sec INTEGER DEFAULT 0,
        attempts INTEGER DEFAULT 1,
        mood TEXT,
        completed_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_record_user_module 
      ON training_records(user_id, module, completed_at)
    ''');

    await db.execute('''
      CREATE TABLE training_contents (
        id TEXT PRIMARY KEY,
        module TEXT NOT NULL,
        sub_module TEXT NOT NULL,
        difficulty INTEGER DEFAULT 1,
        question_type TEXT NOT NULL,
        content_data TEXT NOT NULL,
        audio_path TEXT,
        image_path TEXT,
        version INTEGER DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_content_module_diff 
      ON training_contents(module, sub_module, difficulty)
    ''');

    await db.execute('''
      CREATE TABLE training_plans (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        day_of_week INTEGER NOT NULL,
        module TEXT NOT NULL,
        duration_min INTEGER DEFAULT 10,
        is_active INTEGER DEFAULT 1,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE assessment_results (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        language_score REAL DEFAULT 0,
        social_score REAL DEFAULT 0,
        cognitive_score REAL DEFAULT 0,
        overall_level INTEGER DEFAULT 1,
        assessed_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    // 插入种子数据（训练内容）
    await _insertSeedData(db);
  }

  Future<void> _insertSeedData(Database db) async {
    final batch = db.batch();

    // 词汇学习 - 难度 1
    final vocabItems = [
      {
        'id': 'vocab_1_1',
        'module': 'language',
        'sub_module': 'vocabulary',
        'difficulty': 1,
        'question_type': 'multiple_choice',
        'content_data': '{"question":"找一找苹果在哪里？","options":["苹果","香蕉","橘子","西瓜"],"answer":0,"image":"apple.png"}',
      },
      {
        'id': 'vocab_1_2',
        'module': 'language',
        'sub_module': 'vocabulary',
        'difficulty': 1,
        'question_type': 'multiple_choice',
        'content_data': '{"question":"哪个是小狗？","options":["小猫","小狗","小兔","小鸟"],"answer":1,"image":"dog.png"}',
      },
      {
        'id': 'vocab_1_3',
        'module': 'language',
        'sub_module': 'vocabulary',
        'difficulty': 1,
        'question_type': 'multiple_choice',
        'content_data': '{"question":"这是什么颜色？红色","options":["红色","蓝色","绿色","黄色"],"answer":0,"image":"red.png"}',
      },
      {
        'id': 'vocab_1_4',
        'module': 'language',
        'sub_module': 'vocabulary',
        'difficulty': 1,
        'question_type': 'drag_match',
        'content_data': '{"question":"把水果放到篮子里","items":["apple","banana","car","orange"],"targets":["fruit","fruit","vehicle","fruit"],"images":["apple.png","banana.png","car.png","orange.png"]}',
      },
      {
        'id': 'vocab_1_5',
        'module': 'language',
        'sub_module': 'vocabulary',
        'difficulty': 1,
        'question_type': 'multiple_choice',
        'content_data': '{"question":"找一找哪个是杯子？","options":["杯子","盘子","勺子","碗"],"answer":0,"image":"cup.png"}',
      },
      // 难度 2
      {
        'id': 'vocab_2_1',
        'module': 'language',
        'sub_module': 'vocabulary',
        'difficulty': 2,
        'question_type': 'multiple_choice',
        'content_data': '{"question":"小朋友在做什么？","options":["吃饭","睡觉","跑步","画画"],"answer":0,"image":"eating.png"}',
      },
      {
        'id': 'vocab_2_2',
        'module': 'language',
        'sub_module': 'vocabulary',
        'difficulty': 2,
        'question_type': 'multiple_choice',
        'content_data': '{"question":"这是什么天气？下雨了","options":["晴天","下雨","下雪","刮风"],"answer":1,"image":"rain.png"}',
      },
      {
        'id': 'vocab_2_3',
        'module': 'language',
        'sub_module': 'vocabulary',
        'difficulty': 2,
        'question_type': 'drag_match',
        'content_data': '{"question":"把动物和它们的家连起来","items":["小鸟","小鱼","小羊","小鸡"],"targets":["鸟巢","水里","草地","鸡窝"],"images":["bird.png","fish.png","sheep.png","chick.png"]}',
      },
      {
        'id': 'vocab_2_4',
        'module': 'language',
        'sub_module': 'vocabulary',
        'difficulty': 2,
        'question_type': 'multiple_choice',
        'content_data': '{"question":"哪个是交通工具？","options":["汽车","苹果","桌子","花朵"],"answer":0,"image":"car.png"}',
      },
      // 难度 3
      {
        'id': 'vocab_3_1',
        'module': 'language',
        'sub_module': 'vocabulary',
        'difficulty': 3,
        'question_type': 'multiple_choice',
        'content_data': '{"question":"哪个是正方形的？","options":["正方形","圆形","三角形","长方形"],"answer":0,"image":"square.png"}',
      },
      {
        'id': 'vocab_3_2',
        'module': 'language',
        'sub_module': 'vocabulary',
        'difficulty': 3,
        'question_type': 'multiple_choice',
        'content_data': '{"question":"医生在哪里工作？","options":["医院","学校","超市","公园"],"answer":0,"image":"hospital.png"}',
      },
    ];

    for (final item in vocabItems) {
      batch.insert('training_contents', {
        'id': item['id'],
        'module': item['module'],
        'sub_module': item['sub_module'],
        'difficulty': item['difficulty'],
        'question_type': item['question_type'],
        'content_data': item['content_data'],
        'audio_path': null,
        'image_path': item['image_path'],
        'version': 1,
      });
    }

    // 发音练习种子数据
    final pronunciationItems = [
      {
        'id': 'pron_1_1',
        'content_data': '{"syllable":"a","word":"阿姨","image":"aunt.png"}',
      },
      {
        'id': 'pron_1_2',
        'content_data': '{"syllable":"ma","word":"妈妈","image":"mom.png"}',
      },
      {
        'id': 'pron_1_3',
        'content_data': '{"syllable":"ba","word":"爸爸","image":"dad.png"}',
      },
      {
        'id': 'pron_2_1',
        'content_data': '{"syllable":"mao","word":"小猫","image":"cat.png"}',
      },
      {
        'id': 'pron_2_2',
        'content_data': '{"syllable":"gou","word":"小狗","image":"dog.png"}',
      },
    ];

    for (final item in pronunciationItems) {
      batch.insert('training_contents', {
        'id': item['id'],
        'module': 'language',
        'sub_module': 'pronunciation',
        'difficulty': int.parse(item['id'].split('_')[1]),
        'question_type': 'voice',
        'content_data': item['content_data'],
        'audio_path': null,
        'image_path': item['image_path'],
        'version': 1,
      });
    }

    await batch.commit(noResult: true);
  }

  /// 关闭数据库
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}