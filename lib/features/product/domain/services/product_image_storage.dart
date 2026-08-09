abstract class ProductImageStorage {
  Future<String> persistDraft(String sourcePath);
  Future<void> delete(String relativePath);
}
