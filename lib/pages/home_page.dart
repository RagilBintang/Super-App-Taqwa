import 'dart:async'; //timer countdown
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart'; // carousel slider
import 'package:http/http.dart' as http; // ambil data API
import 'package:geolocator/geolocator.dart'; // decode JSON
import 'package:geocoding/geocoding.dart'; //GPS
import 'package:intl/intl.dart'; // Konversi GPS
import 'package:permission_handler/permission_handler.dart'; // Izin Handler
import 'package:shared_preferences/shared_preferences.dart'; // cache Lokal
import 'package:string_similarity/string_similarity.dart'; // fuzzy match string
import 'dart:convert'; // decode JSON

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

final IcDoa = 'assets/images/ic_menu_doa.png';

class _HomePageState extends State<HomePage> {
  final CarouselController _controller = CarouselController();
  int _currentIndex = 0;
  final posterList = const <String>[
    'assets/images/idul-fitri.jpg',
    'assets/images/idul-adha.jpg',
    'assets/images/ramadhan-kareem.jpg',
    'assets/images/bg-morning.jpg',
    'assets/images/bg-siang.jpg',
    'assets/images/bg-night.jpg',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: <Widget>[
              // =======================
              // [Menu Waktu Sholat By Lokasi]
              // =======================
              _buildHeroSection(),
              // =======================
              // [Menu Section]
              // =======================
              _buildMenuGridSection(),
              // =======================
              // [Carousel Section]
              // =======================
              buildCarouselSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection() {
    return Stack(
      clipBehavior: Clip.none,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 290,
            decoration: BoxDecoration(
              color: Color(0xFFB3E5FC),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
              image: DecorationImage(
                image: AssetImage('assets/images/bg-siang.jpg'),
                fit: BoxFit.cover,
                ),
              ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20, 
              vertical: 20
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Asslamualikum',
                    style: TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Ngargoyoso',
                    style: TextStyle(
                      fontFamily: 'PoppinsSemiBold',
                      fontSize: 22,
                      color: Colors.white,
                    ),
                  ),
                  Text(DateFormat('HH:mm').format(DateTime.now()),style: 
                  TextStyle(fontFamily: 'PoppinsBold', 
                  fontSize: 50, 
                  color: Colors.white,
                  height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =======================
  // [Menu Item Wiedget]
  // =======================
  Widget _buildMenuItem(String iconPath, String title, String routeName) {
    return InkWell(
      onTap: () {},
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(iconPath, width: 35),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(fontFamily: 'PoppinsRegular', fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  // =======================
  // [Menu Grid Section Widget]
  // =======================
  Widget _buildMenuGridSection() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: GridView.count(
        crossAxisCount: 4,
        shrinkWrap: true,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _buildMenuItem(
            IcDoa, //[ICON PATH]
            'Doa', // [TITLE]
            '/doa-harian',
          ), // [ROUTE NAME]
          _buildMenuItem(
            'assets/images/ic_menu_jadwal_sholat.png',
            'Sholat',
            '/Jadwal',
          ),
          _buildMenuItem(
            'assets/images/ic_menu_video_kajian.png',
            'Kajian',
            '/Video',
          ),
          _buildMenuItem('assets/images/ic_menu_zakat.png', 'Zakat', '/Zakat'),
          _buildMenuItem(
            'assets/images/ic_menu_zakat.png',
            'Khutbah',
            '/Khutbah',
          ),
        ],
      ),
    );
  }

  // ===========================
  // [Carousel Section]
  // ===========================
  Widget buildCarouselSection() {
    return Column(
      children: [
        const SizedBox(height: 20),
        //Carousel
        CarouselSlider.builder(
          itemCount: posterList.length,
          itemBuilder: (context, index, realindex) {
            final poster = posterList[index];
            return Container(
              margin: EdgeInsets.all(15),
              child: ClipRRect(
                borderRadius: BorderRadiusGeometry.circular(20),
                child: Image.asset(
                  poster,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            );
          },
          options: CarouselOptions(
            autoPlay: true,
            height: 250,
            enlargeCenterPage: true,
            viewportFraction: 0.7,
            onPageChanged: (index, reason) {
              setState(() => _currentIndex = index);
            },
          ),
        ),

        //DOT INDIKATOR CAROUSEL
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: posterList.asMap().entries.map((entry) {
            return GestureDetector(
              onDoubleTap: () => _currentIndex.animatedToPage(entry.key),
              child: Container(
                width: 10,
                height: 10,
                margin: EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _currentIndex == entry.key
                      ? Colors.amber
                      : Colors.grey,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

extension on int {
  void animatedToPage(int key) {}
}
