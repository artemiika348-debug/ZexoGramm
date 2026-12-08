import 'package:flutter/material.dart';

void main() => runApp(const ZexoGrammApp());

const Color bg = Color(0xFF090A0E);
const Color surface = Color(0xFF17191F);
const Color surface2 = Color(0xFF20232B);
const Color blue = Color(0xFF2997E8);
const Color purple = Color(0xFF8A65F5);
const Color muted = Color(0xFF9297A3);
const Color gold = Color(0xFFFFC45B);

class ZexoGrammApp extends StatelessWidget {
  const ZexoGrammApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ZexoGramm',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(primary: blue, surface: surface),
      useMaterial3: true,
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: surface2, behavior: SnackBarBehavior.floating),
    ),
    home: const LaunchScreen(),
  );
}

/// Фирменный запуск: буква Z рисуется по трём штрихам, как от руки.
class LaunchScreen extends StatefulWidget {
  const LaunchScreen({super.key});
  @override
  State<LaunchScreen> createState() => _LaunchScreenState();
}
class _LaunchScreenState extends State<LaunchScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1900))
      ..forward();
    Future.delayed(const Duration(milliseconds: 2600), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const MainShell(),
          transitionDuration: const Duration(milliseconds: 350),
          transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        ),
      );
    });
  }
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF080B17),
    body: Center(child: AnimatedBuilder(
      animation: controller,
      builder: (_, __) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 150, height: 130,
            child: CustomPaint(painter: ZPainter(controller.value)),
          ),
          const SizedBox(height: 22),
          const Text('ZexoGramm', style: TextStyle(
            fontSize: 27, fontWeight: FontWeight.w600, letterSpacing: .4)),
        ],
      ),
    )),
  );
}
class ZPainter extends CustomPainter {
  final double progress;
  ZPainter(this.progress);
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width*.15, size.height*.20)
      ..lineTo(size.width*.85, size.height*.20)
      ..lineTo(size.width*.15, size.height*.80)
      ..lineTo(size.width*.85, size.height*.80);
    final metrics = path.computeMetrics().toList();
    final total = metrics.fold<double>(0, (v, m) => v+m.length);
    final drawLength = total * progress.clamp(0, 1).toDouble();
    double remaining = drawLength;
    final visible = Path();
    for (final metric in metrics) {
      final take = remaining.clamp(0, metric.length).toDouble();
      if (take > 0) visible.addPath(metric.extractPath(0, take), Offset.zero);
      remaining -= take;
      if (remaining <= 0) break;
    }
    final paint = Paint()
      ..color = const Color(0xFF9A8BFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(visible, paint);
  }
  @override
  bool shouldRepaint(covariant ZPainter oldDelegate) =>
    oldDelegate.progress != progress;
}

class Gift {
  final String id, name, emoji, rarity, collection, desc;
  final int price;
  final bool nft, limited, market;
  final int supply;
  int remaining;
  Gift(this.id, this.name, this.emoji, this.rarity, this.collection,
    this.desc, this.price, {this.nft=false, this.limited=false,
    this.market=false, this.supply=0, this.remaining=0});
}
class OwnedGift {
  final Gift gift;
  final int number;
  int level;
  OwnedGift(this.gift, this.number, {this.level=1});
}
final List<Gift> gifts = [
  Gift('pepe','Plush Pepe','🐸','Коллекционный','Plush Collection',
    'Плюшевый персонаж лимитированной серии.',125000,nft:true,limited:true,
    market:true,supply:100,remaining:7),
  Gift('pepe-gold','Golden Pepe','🐸','Уникальный','Plush Collection',
    'Золотая версия коллекционного персонажа.',250000,nft:true,limited:true,
    market:true,supply:25,remaining:2),
  Gift('pepe-purple','Purple Pepe','🐸','Редкий','Plush Collection',
    'Фиолетовая плюшевая версия.',85000,nft:true,limited:true,
    market:true,supply:500,remaining:31),
  Gift('rose','Eternal Rose','🌹','Редкий','Flowers',
    'Коллекционная роза.',500,nft:true,limited:true,supply:1000,remaining:82),
  Gift('diamond','Diamond','💎','Эпический','Jewels',
    'Сияющий драгоценный камень.',1200,nft:true,limited:true,supply:500,remaining:96),
  Gift('trophy','Champion Cup','🏆','Легендарный','Royal',
    'Кубок победителя.',3500,nft:true,limited:true,supply:200,remaining:18),
  Gift('rocket','Rocket','🚀','Редкий','Space',
    'Подарок для тех, кто всегда движется вперёд.',350,nft:true),
  Gift('moon','Moon Cat','🐈','Эпический','Space',
    'Ночной хранитель коллекции.',900,nft:true,limited:true,supply:750,remaining:211),
  Gift('heart','Heart','💝','Обычный','Classic',
    'Небольшой знак внимания.',50),
  Gift('cake','Birthday Cake','🎂','Обычный','Celebration',
    'Праздничный подарок.',75),
  Gift('bear','Plush Bear','🧸','Редкий','Plush Collection',
    'Мягкий плюшевый мишка.',600,nft:true,limited:true,supply:800,remaining:176),
  Gift('duck','Lucky Duck','🦆','Редкий','Funny',
    'Коллекционная уточка.',420,nft:true,limited:true,supply:900,remaining:309),
  Gift('crown','Royal Crown','👑','Легендарный','Royal',
    'Королевская корона.',5000,nft:true,limited:true,supply:100,remaining:9),
  Gift('flower','Flower','🌸','Обычный','Flowers',
    'Нежный цветочный подарок.',90),
  Gift('lollipop','Lollipop','🍭','Обычный','Classic',
    'Яркий сладкий подарок.',60),
  Gift('coffee','Coffee','☕','Обычный','Classic',
    'Небольшой знак внимания.',40),
  Gift('hat','Top Hat','🎩','Эпический','Royal',
    'Элегантный коллекционный цилиндр.',1400,nft:true,limited:true,supply:350,remaining:49),
  Gift('orb','Magic Orb','🔮','Редкий','Magic',
    'Мистический шар.',700,nft:true,limited:true,supply:700,remaining:125),
  Gift('parrot','Parrot','🦜','Эпический','Funny',
    'Яркий коллекционный персонаж.',1100,nft:true,limited:true,supply:450,remaining:62),
  Gift('snow','Snow Globe','❄️','Редкий','Seasonal',
    'Зимняя миниатюра.',300,nft:true,limited:true,supply:1200,remaining:644),
];
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}
class _MainShellState extends State<MainShell> {
  int tab=0, stars=250000, serial=1001;
  final List<OwnedGift> owned=[];
  final List<String> backgrounds=['Aurora','Emerald','Royal Purple','Black Gold','Diamond Blue','Rainbow','Velvet','Galaxy'];
  String chosenBackground='Aurora';
  void buy(Gift gift) {
    if (stars < gift.price) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Недостаточно Stars')));
      return;
    }
    if (gift.limited && gift.remaining<=0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Тираж закончился')));
      return;
    }
    setState(() {
      stars-=gift.price;
      if(gift.limited) gift.remaining--;
      owned.insert(0,OwnedGift(gift,serial++));
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${gift.name} добавлен в коллекцию')));
  }
  @override
  Widget build(BuildContext context) {
    final pages=[
      const ChatsScreen(),
      StoreScreen(stars:stars, owned:owned, onBuy:buy,
        backgrounds:backgrounds, selectedBackground:chosenBackground,
        onBackground:(v)=>setState(()=>chosenBackground=v)),
      ProfileScreen(owned:owned, background:chosenBackground),
      SettingsScreen(stars:stars, onAdd:()=>setState(()=>stars+=500)),
    ];
    return Scaffold(
      body: SafeArea(child: pages[tab]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF111318),
        indicatorColor: blue.withOpacity(.16),
        selectedIndex:tab,
        onDestinationSelected:(v)=>setState(()=>tab=v),
        destinations:const [
          NavigationDestination(icon:Icon(Icons.chat_bubble_outline),selectedIcon:Icon(Icons.chat_bubble),label:'Чаты'),
          NavigationDestination(icon:Icon(Icons.card_giftcard),selectedIcon:Icon(Icons.card_giftcard),label:'Подарки'),
          NavigationDestination(icon:Icon(Icons.person_outline),selectedIcon:Icon(Icons.person),label:'Профиль'),
          NavigationDestination(icon:Icon(Icons.settings_outlined),selectedIcon:Icon(Icons.settings),label:'Настройки'),
        ],
      ),
    );
  }
}

class StoreScreen extends StatefulWidget {
  final int stars;
  final List<OwnedGift> owned;
  final ValueChanged<Gift> onBuy;
  final List<String> backgrounds;
  final String selectedBackground;
  final ValueChanged<String> onBackground;
  const StoreScreen({super.key,required this.stars,required this.owned,
    required this.onBuy,required this.backgrounds,required this.selectedBackground,
    required this.onBackground});
  @override
  State<StoreScreen> createState()=>_StoreScreenState();
}
class _StoreScreenState extends State<StoreScreen> with SingleTickerProviderStateMixin {
  late final TabController tabs;
  String category='Все', query='';
  final categories=['Все','NFT','Лимитки','Plush','Редкие','Эпические','Легендарные'];
  @override
  void initState(){super.initState();tabs=TabController(length:3,vsync:this);}
  @override
  void dispose(){tabs.dispose();super.dispose();}
  List<Gift> get filtered=>gifts.where((g){
    final q=g.name.toLowerCase().contains(query.toLowerCase())||g.collection.toLowerCase().contains(query.toLowerCase());
    bool c=true;
    if(category=='NFT')c=g.nft;
    if(category=='Лимитки')c=g.limited;
    if(category=='Plush')c=g.collection=='Plush Collection';
    if(category=='Редкие')c=g.rarity=='Редкий';
    if(category=='Эпические')c=g.rarity=='Эпический';
    if(category=='Легендарные')c=g.rarity=='Легендарный'||g.rarity=='Уникальный'||g.rarity=='Коллекционный';
    return q&&c;
  }).toList();
  @override
  Widget build(BuildContext context)=>Column(children:[
    Padding(padding:const EdgeInsets.fromLTRB(16,12,16,8),child:Row(children:[
      const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('Купить подарок',style:TextStyle(fontSize:21,fontWeight:FontWeight.w700)),
        SizedBox(height:3),Text('Коллекции ZexoGramm',style:TextStyle(color:muted,fontSize:12)),
      ])),
      Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:9),
        decoration:BoxDecoration(color:surface2,borderRadius:BorderRadius.circular(22)),
        child:Text('⭐ ${widget.stars}',style:const TextStyle(fontWeight:FontWeight.bold))),
    ])),
    TabBar(controller:tabs,indicatorColor:blue,labelColor:blue,unselectedLabelColor:muted,
      tabs:const[Tab(text:'Подарки'),Tab(text:'Фоны'),Tab(text:'Коллекция')]),
    Expanded(child:TabBarView(controller:tabs,children:[shop(),backgroundPage(),collectionPage()])),
  ]);
  Widget shop()=>Column(children:[
    Padding(padding:const EdgeInsets.fromLTRB(12,10,12,7),child:TextField(
      onChanged:(v)=>setState(()=>query=v),
      decoration:InputDecoration(hintText:'Поиск подарков',prefixIcon:const Icon(Icons.search),
        filled:true,fillColor:surface,border:OutlineInputBorder(borderRadius:BorderRadius.circular(13),borderSide:BorderSide.none),
        contentPadding:const EdgeInsets.symmetric(vertical:0)))),
    SizedBox(height:42,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:10),
      children:categories.map((c)=>Padding(padding:const EdgeInsets.only(right:6),child:ChoiceChip(
        label:Text(c),selected:category==c,selectedColor:blue.withOpacity(.25),
        onSelected:(_)=>setState(()=>category=c)))).toList())),
    Expanded(child:GridView.builder(
      padding:const EdgeInsets.fromLTRB(9,8,9,14),
      gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:3,
        crossAxisSpacing:7,mainAxisSpacing:8,childAspectRatio:.78),
      itemCount:filtered.length,
      itemBuilder:(context,i)=>GiftTile(gift:filtered[i],onTap:()=>showGift(filtered[i])))),
  ]);
  void showGift(Gift gift)=>showModalBottomSheet(context:context,backgroundColor:surface,
    isScrollControlled:true,shape:const RoundedRectangleBorder(borderRadius:BorderRadius.vertical(top:Radius.circular(22))),
    builder:(ctx)=>Padding(padding:const EdgeInsets.fromLTRB(20,18,20,28),child:Column(mainAxisSize:MainAxisSize.min,children:[
      Container(width:38,height:4,decoration:BoxDecoration(color:muted,borderRadius:BorderRadius.circular(8))),
      const SizedBox(height:20),GiftArt(gift:gift,size:112),
      const SizedBox(height:14),Text(gift.name,style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
      const SizedBox(height:5),Text(gift.collection,style:const TextStyle(color:muted)),
      const SizedBox(height:12),Wrap(spacing:6,children:[
        InfoPill(gift.rarity),if(gift.nft)const InfoPill('NFT • демо'),
        if(gift.limited)const InfoPill('Лимитка')]),
      const SizedBox(height:12),Text(gift.desc,textAlign:TextAlign.center,style:const TextStyle(color:muted)),
      if(gift.limited)Padding(padding:const EdgeInsets.only(top:12),child:Text(
        'Осталось ${gift.remaining} из ${gift.supply}',style:const TextStyle(color:gold))),
      const SizedBox(height:18),SizedBox(width:double.infinity,child:FilledButton(
        onPressed:gift.limited&&gift.remaining==0?null:(){Navigator.pop(ctx);widget.onBuy(gift);},
        child:Text(gift.remaining==0&&gift.limited?'Распродано':'Купить за ⭐ ${gift.price}'))),
    ])));
  Widget backgroundPage()=>GridView.builder(
    padding:const EdgeInsets.all(14),itemCount:widget.backgrounds.length,
    gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,
      crossAxisSpacing:10,mainAxisSpacing:10,childAspectRatio:1.35),
    itemBuilder:(context,i){
      final name=widget.backgrounds[i];final colors=bgColors[i%bgColors.length];
      return InkWell(onTap:()=>widget.onBackground(name),borderRadius:BorderRadius.circular(16),
        child:Container(decoration:BoxDecoration(gradient:LinearGradient(colors:colors),
          borderRadius:BorderRadius.circular(16),border:Border.all(
            color:widget.selectedBackground==name?Colors.white:Colors.white12,width:widget.selectedBackground==name?2:1)),
          child:Stack(children:[Positioned(left:12,bottom:12,child:Text(name,style:const TextStyle(fontWeight:FontWeight.bold))),
            if(widget.selectedBackground==name)const Positioned(right:10,top:10,child:Icon(Icons.check_circle))])));
    });
  Widget collectionPage()=>widget.owned.isEmpty?const Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
    Text('🎁',style:TextStyle(fontSize:58)),SizedBox(height:10),Text('Коллекция пока пуста'),
    SizedBox(height:5),Text('Купленные подарки появятся здесь',style:TextStyle(color:muted))]))
    :GridView.builder(padding:const EdgeInsets.all(12),itemCount:widget.owned.length,
      gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:3,crossAxisSpacing:8,mainAxisSpacing:8,childAspectRatio:.8),
      itemBuilder:(context,i){final item=widget.owned[i];return Container(
        decoration:BoxDecoration(color:surface,borderRadius:BorderRadius.circular(13)),
        padding:const EdgeInsets.all(7),child:Column(children:[Expanded(child:GiftArt(gift:item.gift,size:70)),
          Text(item.gift.name,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:11)),
          Text('#${item.number}',style:const TextStyle(color:gold,fontSize:10))]));});
}

const bgColors=[
 [Color(0xFF246A85),Color(0xFF6B4E9D)],[Color(0xFF174F3C),Color(0xFF5F987A)],
 [Color(0xFF51308C),Color(0xFF17152D)],[Color(0xFF171717),Color(0xFF9C762F)],
 [Color(0xFF235E9D),Color(0xFF74C5D8)],[Color(0xFFB44B9A),Color(0xFF4A78C7)],
 [Color(0xFF754B65),Color(0xFF302B46)],[Color(0xFF101A49),Color(0xFF6550B2)],
];
class GiftTile extends StatelessWidget{
 final Gift gift;final VoidCallback onTap;
 const GiftTile({super.key,required this.gift,required this.onTap});
 @override Widget build(BuildContext context)=>InkWell(onTap:onTap,borderRadius:BorderRadius.circular(9),
  child:Container(decoration:BoxDecoration(color:const Color(0xFF1B1D22),borderRadius:BorderRadius.circular(9)),
   child:Stack(children:[
    Positioned.fill(child:Padding(padding:const EdgeInsets.fromLTRB(5,8,5,28),child:GiftArt(gift:gift,size:78))),
    if(gift.limited)const Positioned(right:5,top:5,child:Icon(Icons.bookmark, size:15,color:Color(0xFF45D66F))),
    if(gift.market)const Positioned(left:4,top:4,child:Text('MARKET',style:TextStyle(fontSize:7,color:gold,fontWeight:FontWeight.bold))),
    Positioned(left:3,right:3,bottom:5,child:Column(children:[
      Text(gift.name,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:9,fontWeight:FontWeight.w600)),
      const SizedBox(height:3),Text('⭐ ${gift.price}',style:const TextStyle(fontSize:10,color:gold,fontWeight:FontWeight.bold)),
    ])),
   ])));
}
class GiftArt extends StatelessWidget{
 final Gift gift;final double size;
 const GiftArt({super.key,required this.gift,required this.size});
 @override Widget build(BuildContext context){
  final colors=gift.collection=='Plush Collection'?[const Color(0xFF356D50),const Color(0xFF172E27)]
    :gift.rarity=='Легендарный'||gift.rarity=='Уникальный'?[const Color(0xFF9A7338),const Color(0xFF392B20)]
    :gift.rarity=='Эпический'?[const Color(0xFF574A9A),const Color(0xFF25223F)]
    :[const Color(0xFF334B66),const Color(0xFF202A3A)];
  return Container(width:size,height:size,decoration:BoxDecoration(
   gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:colors),
   borderRadius:BorderRadius.circular(size*.19)),
   child:Center(child:Text(gift.emoji,style:TextStyle(fontSize:size*.48))));
 }
}
class InfoPill extends StatelessWidget{
 final String text;const InfoPill(this.text,{super.key});
 @override Widget build(BuildContext context)=>Container(
  padding:const EdgeInsets.symmetric(horizontal:10,vertical:6),
  decoration:BoxDecoration(color:blue.withOpacity(.15),borderRadius:BorderRadius.circular(20)),
  child:Text(text,style:const TextStyle(fontSize:11,color:Color(0xFF9DCFFF))));
}

class ChatsScreen extends StatelessWidget{
 const ChatsScreen({super.key});
 final names=const ['Избранное','ZexoGramm News','Общий чат','Артём','Starsgramm'];
 final messages=const ['Сохранённые сообщения','Новости и обновления','Добро пожаловать!','Отправил подарок 🎁','Новые коллекции уже здесь'];
 final emojis=const ['⭐','Z','🌐','A','🎁'];
 @override Widget build(BuildContext context)=>Column(children:[
  Padding(padding:const EdgeInsets.fromLTRB(16,12,16,8),child:Row(children:[
   const Expanded(child:Text('ZexoGramm',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold))),
   IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const SearchScreen())),icon:const Icon(Icons.search)),
   IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const NewMessageScreen())),icon:const Icon(Icons.edit))
  ])),
  Expanded(child:ListView.builder(itemCount:names.length,itemBuilder:(context,i)=>ListTile(
   leading:CircleAvatar(radius:25,backgroundColor:surface2,child:Text(emojis[i],style:const TextStyle(fontSize:21))),
   title:Text(names[i],style:const TextStyle(fontWeight:FontWeight.w600)),
   subtitle:Text(messages[i],maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:muted)),
   trailing:Text(i==0?'':i==1?'12:40':'Вчера',style:const TextStyle(color:muted,fontSize:10)),
   onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ChatScreen(name:names[i],emoji:emojis[i]))),
  )))
 ]);
}
class SearchScreen extends StatelessWidget{
 const SearchScreen({super.key});
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Поиск')),body:const Padding(
  padding:EdgeInsets.all(16),child:TextField(decoration:InputDecoration(hintText:'Поиск сообщений и чатов',prefixIcon:Icon(Icons.search),filled:true))));
}
class NewMessageScreen extends StatelessWidget{
 const NewMessageScreen({super.key});
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Новое сообщение')),body:const Center(child:Text('Контакты появятся после подключения аккаунтов.'))));
}
class ChatScreen extends StatefulWidget{
 final String name,emoji;const ChatScreen({super.key,required this.name,required this.emoji});
 @override State<ChatScreen> createState()=>_ChatScreenState();
}
class _ChatScreenState extends State<ChatScreen>{
 final controller=TextEditingController();final messages=<String>['Добро пожаловать в ZexoGramm!'];
 @override void dispose(){controller.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>Scaffold(
  appBar:AppBar(title:Row(children:[CircleAvatar(backgroundColor:surface2,child:Text(widget.emoji)),const SizedBox(width:10),Text(widget.name)])),
  body:Column(children:[
   Expanded(child:ListView(padding:const EdgeInsets.all(12),children:messages.map((m)=>Align(
    alignment:Alignment.centerRight,child:Container(margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.all(12),
     decoration:BoxDecoration(color:const Color(0xFF254D70),borderRadius:BorderRadius.circular(15)),
     child:Text(m)))).toList())),
   SafeArea(top:false,child:Padding(padding:const EdgeInsets.all(8),child:Row(children:[
    IconButton(onPressed:()=>ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Вложения появятся в следующем обновлении'))),icon:const Icon(Icons.attach_file)),
    Expanded(child:TextField(controller:controller,decoration:InputDecoration(hintText:'Сообщение',filled:true,fillColor:surface,border:OutlineInputBorder(borderRadius:BorderRadius.circular(24),borderSide:BorderSide.none)))),
    IconButton(onPressed:(){final text=controller.text.trim();if(text.isNotEmpty){setState(()=>messages.add(text));controller.clear();}},icon:const Icon(Icons.send,color:blue))
   ])))
  ]));
}

class ProfileScreen extends StatelessWidget{
 final List<OwnedGift> owned;final String background;
 const ProfileScreen({super.key,required this.owned,required this.background});
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(14),children:[
  const Text('Профиль',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
  const SizedBox(height:14),
  Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(
   gradient:const LinearGradient(colors:[Color(0xFF263B62),Color(0xFF413064)]),borderRadius:BorderRadius.circular(18)),
   child:const Column(children:[
    CircleAvatar(radius:39,backgroundColor:Color(0xFF62A1D8),child:Text('Z',style:TextStyle(fontSize:38))),
    SizedBox(height:10),Text('Пользователь Zexo',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
    Text('@zexo_user',style:TextStyle(color:Colors.white70)),SizedBox(height:7),
    Text('Мой мир в ZexoGramm ✨')
   ])),
  const SizedBox(height:16),
  Card(color:surface,child:Column(children:[
   ListTile(leading:const Icon(Icons.person_outline,color:blue),title:const Text('Изменить профиль'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const EditProfileScreen()))),
   ListTile(leading:const Icon(Icons.card_giftcard,color:gold),title:const Text('Подарки'),trailing:Text('${owned.length}')),
   ListTile(leading:const Icon(Icons.wallpaper,color:purple),title:const Text('Фон профиля'),trailing:Text(background)),
  ])),
  const SizedBox(height:12),const Text('Моя коллекция',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
  const SizedBox(height:10),
  if(owned.isEmpty)const Text('Пока нет подарков',style:TextStyle(color:muted))
  else Wrap(spacing:9,runSpacing:9,children:owned.map((o)=>Column(children:[
   GiftArt(gift:o.gift,size:75),SizedBox(width:75,child:Text(o.gift.name,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:10)))
  ])).toList()),
 ]);
}
class EditProfileScreen extends StatefulWidget{
 const EditProfileScreen({super.key});
 @override State<EditProfileScreen> createState()=>_EditProfileScreenState();
}
class _EditProfileScreenState extends State<EditProfileScreen>{
 final name=TextEditingController(text:'Пользователь Zexo');
 final username=TextEditingController(text:'zexo_user');
 final bio=TextEditingController(text:'Мой мир в ZexoGramm ✨');
 @override void dispose(){name.dispose();username.dispose();bio.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Изменить профиль')),
  body:ListView(padding:const EdgeInsets.all(16),children:[
   const Center(child:CircleAvatar(radius:42,backgroundColor:surface2,child:Text('Z',style:TextStyle(fontSize:38)))),
   const SizedBox(height:20),TextField(controller:name,decoration:const InputDecoration(labelText:'Имя')),
   TextField(controller:username,decoration:const InputDecoration(labelText:'Имя пользователя')),
   TextField(controller:bio,maxLines:3,decoration:const InputDecoration(labelText:'О себе')),
   const SizedBox(height:20),FilledButton(onPressed:()=>Navigator.pop(context),child:const Text('Сохранить'))
  ]));
}

class SettingsScreen extends StatelessWidget{
 final int stars;final VoidCallback onAdd;
 const SettingsScreen({super.key,required this.stars,required this.onAdd});
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.fromLTRB(14,12,14,20),children:[
  Row(children:[const Expanded(child:Text('Настройки',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold))),
   IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const SearchScreen())),icon:const Icon(Icons.search))]),
  Card(color:surface,child:const ListTile(leading:CircleAvatar(backgroundColor:Color(0xFF438DCA),child:Text('Z')),
   title:Text('Пользователь Zexo'),subtitle:Text('@zexo_user'),trailing:Icon(Icons.qr_code))),
  const SizedBox(height:10),
  Card(color:surface,child:Column(children:[
   settingTile(Icons.devices,'Устройства','Активные сеансы'),
   settingTile(Icons.battery_charging_full,'Энергосбережение','Автоматические настройки'),
   settingTile(Icons.language,'Язык','Русский'),
   settingTile(Icons.lock_outline,'Конфиденциальность',''),
   settingTile(Icons.notifications_none,'Уведомления',''),
  ])),
  const SizedBox(height:12),
  Card(color:surface,child:Column(children:[
   settingTile(Icons.star,'Telegram Premium','Дополнительные возможности',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const PremiumScreen()))),
   settingTile(Icons.stars,'Звёзды ZexoGramm','Баланс: ⭐ $stars',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>StarsScreen(stars:stars,onAdd:onAdd)))),
   settingTile(Icons.card_giftcard,'Отправить подарок',''),
  ])),
  const SizedBox(height:12),
  Card(color:surface,child:Column(children:[
   settingTile(Icons.help_outline,'Задать вопрос',''),
   settingTile(Icons.info_outline,'Возможности ZexoGramm',''),
   settingTile(Icons.policy_outlined,'Политика конфиденциальности',''),
  ])),
  const SizedBox(height:14),
  const Text('Некоторые пункты пока являются демонстрационными. Для реальных аккаунтов, синхронизации, звонков, платежей и NFT нужен сервер.',style:TextStyle(color:muted,fontSize:11)),
 ]);
}
Widget settingTile(IconData icon,String title,String subtitle,{VoidCallback? onTap})=>ListTile(
 dense:true,leading:Icon(icon,color:blue),title:Text(title),subtitle:subtitle.isEmpty?null:Text(subtitle,style:const TextStyle(color:muted,fontSize:11)),
 trailing:const Icon(Icons.chevron_right,color:muted,size:18),onTap:onTap);

class StarsScreen extends StatelessWidget{
 final int stars;final VoidCallback onAdd;
 const StarsScreen({super.key,required this.stars,required this.onAdd});
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Звёзды ZexoGramm')),
 body:ListView(padding:const EdgeInsets.all(16),children:[
  Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF44368D),Color(0xFF1D4B76)]),borderRadius:BorderRadius.circular(18)),
   child:Column(children:[const Text('Ваш баланс',style:TextStyle(color:Colors.white70)),const SizedBox(height:8),
    Text('⭐ $stars',style:const TextStyle(fontSize:30,fontWeight:FontWeight.bold)),const SizedBox(height:12),
    FilledButton(onPressed:onAdd,child:const Text('+500 тестовых Stars'))])),
  const SizedBox(height:14),const Text('История операций',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
  const ListTile(leading:Icon(Icons.card_giftcard,color:gold),title:Text('Покупки подарков'),subtitle:Text('Демонстрационная история')),
 ]));
}
class PremiumScreen extends StatelessWidget{
 const PremiumScreen({super.key});
 @override Widget build(BuildContext context)=>Scaffold(
  appBar:AppBar(title:const Text('ZexoGramm Premium')),
  body:ListView(padding:const EdgeInsets.all(18),children:[
   const SizedBox(height:16),const Icon(Icons.star_rounded,size:82,color:Color(0xFF9B83FF)),
   const SizedBox(height:12),const Text('Premium',textAlign:TextAlign.center,style:TextStyle(fontSize:30,fontWeight:FontWeight.bold)),
   const SizedBox(height:8),const Text('Больше возможностей для общения и персонализации.',textAlign:TextAlign.center,style:TextStyle(color:muted)),
   const SizedBox(height:24),
   premiumFeature(Icons.speed,'Быстрая загрузка','Приоритетная обработка медиа'),
   premiumFeature(Icons.palette,'Эксклюзивное оформление','Дополнительные темы и иконки'),
   premiumFeature(Icons.card_giftcard,'Особые подарки','Доступ к премиальным коллекциям'),
   premiumFeature(Icons.verified,'Значок Premium','Отметка в профиле'),
   const SizedBox(height:22),FilledButton(onPressed:()=>ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content:Text('Подписка пока не подключена'))),child:const Text('Подписка скоро появится')),
   const SizedBox(height:8),const Text('Платежи пока не подключены. Эта страница — макет.',textAlign:TextAlign.center,style:TextStyle(color:muted,fontSize:11)),
  ]));
}
Widget premiumFeature(IconData icon,String title,String subtitle)=>ListTile(
 leading:CircleAvatar(backgroundColor:purple.withOpacity(.18),child:Icon(icon,color:purple)),
 title:Text(title),subtitle:Text(subtitle,style:const TextStyle(color:muted,fontSize:12)));
