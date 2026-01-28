import 'package:agrimarket/views/constants/sizes.dart';
import 'package:flutter/material.dart';

import '../../constants/imagesString.dart';
import 'cicons.dart';
import 'cshow_dialog.dart';
import 'ctext.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
   bool _isDarkMode = false; 
  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }
  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      
      drawer: Drawer(   
          elevation: 0,
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.only(
                  bottomRight: Radius.circular(TSizes.borderRaduisLg))),
          child: ListView(
            children: [
              UserAccountsDrawerHeader(
                onDetailsPressed: () {
                  

                },
                currentAccountPictureSize: Size(80, 80),
                decoration:  BoxDecoration(
                color: _isDarkMode?Color.fromARGB(221, 49, 75, 75): Color.fromRGBO(52, 229, 188, 1),
                    borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(TSizes.borderRaduisLg),
                    bottomRight: Radius.circular(TSizes.borderRaduisLg))),  
                accountName:CustomText(
                  title: "Suhail Nasher",
                color: _isDarkMode?Colors.white:Colors.black,
                  size: TSizes.fontSizeLg,
                ),
                accountEmail: CustomText(
                  title: "suhail0nasher@email.com",
                color: _isDarkMode?Colors.white:Colors.black,
                  size: TSizes.fontSizeSm,
                ),
                // currentAccountPicture: CustomImages(imagesPath:TImage.user),
                currentAccountPicture: const CircleAvatar(backgroundImage: AssetImage(TImage.user),),
                ),
              
              Card(
                // color: _isDarkMode?Color.fromARGB(221, 49, 75, 75):Color.fromARGB(255, 133, 237, 232),
                elevation: 3,
                child: ListTile(
                  trailing: CustomText(
                    title: "الاعدادات",
                    size: TSizes.fontSizeLg,
                    color: _isDarkMode ? Colors.white : Colors.black,
                  ),
                  leading: CustomIcon(icon: Icons.settings),
                  onTap: () {},
                ),
              ),
              Card(
                
                elevation: 3,
                child: ListTile(
                  trailing: CustomText(
                    title: "المفضلات",
                    size: TSizes.fontSizeLg,
                  ),
                  leading: CustomIcon(
                    icon: Icons.favorite,
                    color: Colors.red,
                  ),
                  onTap: () {},
                ),
              ),
              Card(
                elevation: 3,
                child: ListTile(
                  trailing: CustomText(
                    title: _isDarkMode?'الوضع الغامق':'الوضع الفاتح',
                    
                    size: TSizes.fontSizeLg,
                  ),
                  onTap: () {
                    _toggleTheme();
                  },
                ),
              ),
              Card(
                elevation: 3,
                child: ListTile(
                  trailing: CustomText(
                    title: "عن التطبيق",
                    size: TSizes.fontSizeLg,
                  ),
                  leading: CustomIcon(icon: Icons.info_outline),
                  onTap: () {},
                ),
              ),
              Card(
                elevation: 3,
                child: ListTile(
                  trailing: CustomText(
                    title: "من نحن",
                    size: TSizes.fontSizeLg,
                  ),
                  leading: CustomIcon(icon: Icons.groups),
                  onTap: () {},
                ),
              ),
               Card(
                elevation: 3,
                child: ListTile(
                  trailing: CustomText(
                    title: "تسجيل الخروج",
                    size: TSizes.fontSizeLg,
                  ),
                  leading: CustomIcon(icon: Icons.logout),
                  onTap: () {
                    showExitDialog(context);
                  },
                ),
              ),

            ],
          )),
      appBar: AppBar(
        title: CustomText(title: "Suhail Cars"),
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        flexibleSpace: Container(
          height: 200,
          decoration:  BoxDecoration(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(25),
            ),
            // color: Color.fromRGBO(52, 229, 188, 1),
           color: _isDarkMode?Color.fromARGB(221, 49, 75, 75): Color.fromRGBO(52, 229, 188, 1),

          ),
        ),
      ),
      
      //  body:Body(),
      

      
      
    );
  }
}