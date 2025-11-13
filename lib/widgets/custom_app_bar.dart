import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool isHomeActive;
  final bool isSearchActive;
  final bool isSearchVisible;
  final VoidCallback onHomeTap;
  final VoidCallback onSearchTap;
  final Function(String)? onSearchChanged;
  final Function(String)? onSearchSubmit;

  const CustomAppBar({
    super.key,
    required this.isHomeActive,
    required this.isSearchActive,
    required this.isSearchVisible,
    required this.onHomeTap,
    required this.onSearchTap,
    this.onSearchChanged,
    this.onSearchSubmit,
  });

  static const double _appBarHeight = 60.0;
  static const double _searchBarHeight = 55.0;

  @override
  Size get preferredSize => Size.fromHeight(
    _appBarHeight + (isSearchActive ? _searchBarHeight : 0.0),
  );

  Widget _buildSearchBar(BuildContext context) {
    final TextEditingController searchController = TextEditingController();

    void submitSearch() {
      final query = searchController.text.trim();
      if (query.isNotEmpty) {
        onSearchSubmit?.call(query);
      }
    }

    return Container(
      height: _searchBarHeight,
      color: const Color(0xFF1D293D),
      padding: const EdgeInsets.symmetric(horizontal: 25.0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15.0),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(25),
              ),
              child: TextField(
                controller: searchController,
                autofocus: true,
                onChanged: onSearchChanged,
                decoration: const InputDecoration(
                  hintText: 'Pesquisar Perfil',
                  hintStyle: TextStyle(
                    color: Colors.blueGrey,
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                ),
                style: const TextStyle(color: Colors.black, fontSize: 16),
              ),
            ),
          ),

          const SizedBox(width: 15),

          InkWell(
            onTap: submitSearch,
            child: const Icon(Icons.send, color: Colors.white, size: 35),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color activeColor = Colors.blue.shade400;
    final Color inactiveColor = Colors.white;

    final Color homeIconColor = isHomeActive ? activeColor : inactiveColor;
    final Color searchIconColor = isSearchActive ? activeColor : inactiveColor;

    final List<Widget> actionsList = [
      if (isSearchVisible)
        IconButton(
          icon: Icon(Icons.search, color: searchIconColor, size: 40),
          onPressed: onSearchTap,
          tooltip: 'Pesquisar',
        ),
      const SizedBox(width: 15),
    ];

    final PreferredSizeWidget? bottomWidget = isSearchActive
        ? PreferredSize(
            preferredSize: const Size.fromHeight(_searchBarHeight),
            child: _buildSearchBar(context),
          )
        : null;

    return AppBar(
      toolbarHeight: preferredSize.height,
      backgroundColor: Color(0xFF0F172B),
      leading: Padding(
        padding: const EdgeInsets.only(left: 15),
        child: IconButton(
          icon: Icon(Icons.home, color: homeIconColor, size: 40),
          onPressed: onHomeTap,
          tooltip: 'Home',
        ),
      ),
      title: null,
      actions: actionsList,
      automaticallyImplyLeading: false,
      bottom: bottomWidget,
    );
  }
}
