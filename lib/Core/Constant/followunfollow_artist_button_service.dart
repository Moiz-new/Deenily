// --- Follow Button Widget ---
import 'package:deenily/modules/search/apiservices/artist_apiservice.dart';
import 'package:flutter/material.dart';
import '../../../Core/Constant/followunfollow_artist_button_service.dart';

class FollowButton extends StatefulWidget {
  final String artistId;
  final String userToken;
  final bool isFollowed;
  final Function(bool) onFollowToggle;

  const FollowButton({
    super.key,
    required this.artistId,
    required this.userToken,
    required this.isFollowed,
    required this.onFollowToggle,
  });

  @override
  State<FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends State<FollowButton> {
  late bool _isFollowed;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _isFollowed = widget.isFollowed;
  }

  void _toggleFollow() async {
    setState(() => _loading = true);

    bool success = false;
    if (_isFollowed) {
      success = await ArtistService.unfollowArtist(
        artistId: widget.artistId,
      );
    } else {
      success = await ArtistService.followArtist(
        artistId: widget.artistId,
      );
    }

    if (success) {
      setState(() => _isFollowed = !_isFollowed);
      widget.onFollowToggle(_isFollowed);
    }

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? const SizedBox(
      width: 24,
      height: 24,
      child: CircularProgressIndicator(strokeWidth: 2),
    )
        : IconButton(
      icon: Icon(
        _isFollowed ? Icons.check : Icons.add,
        color: Colors.black,
      ),
      onPressed: _toggleFollow,
    );
  }
}
