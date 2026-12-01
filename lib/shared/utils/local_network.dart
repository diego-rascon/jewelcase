/// Whether [host] is on a local network: localhost, private / link-local /
/// carrier-grade NAT (e.g. Tailscale) IPv4 ranges, IPv6 ULA and link-local
/// addresses, or a local-only domain name.
bool isLocalNetworkHost(String host) {
  final h = host.toLowerCase();
  if (h == 'localhost' || h.endsWith('.local') || h.endsWith('.lan') || h.endsWith('.home.arpa')) return true;
  if (h.contains(':')) return h == '::1' || h.startsWith('fc') || h.startsWith('fd') || h.startsWith('fe80');
  final parts = h.split('.').map(int.tryParse).toList();
  if (parts.length != 4 || parts.any((p) => p == null || p < 0 || p > 255)) return false;
  final [a, b, _, _] = parts.cast<int>();
  return a == 10 ||
      a == 127 ||
      (a == 172 && b >= 16 && b <= 31) ||
      (a == 192 && b == 168) ||
      (a == 169 && b == 254) ||
      (a == 100 && b >= 64 && b <= 127);
}
