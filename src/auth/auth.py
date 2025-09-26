# ---------------------------
# AuthMixin
# ---------------------------
import random

from utils.cache import ChatCache


class AuthMixin:
    def __init__(self, cache: ChatCache):
        self.cache = cache
        self.api_key = None
        self.pin = None

    def load_auth(self):
        if self.pin is None and (data := self.cache.get_auth_data()):
            self.api_key = data["api_key"]
            self.pin = data["pin"]
        return self.pin is not None

    def get_auth_data(self):
        return self.cache.get_auth_data()

    def save_auth(self):
        self.cache.save_auth_data(self.api_key, self.pin)

    def reset_auth(self):
        self.api_key = None
        self.pin = None
        self.cache.clear_auth_data()

    def set_api_key(self, api_key):
        # Здесь реальный запрос к OpenRouter
        self.api_key = api_key

    def generate_pin(self):
        self.pin = str(random.randint(1000, 9999))
        self.save_auth()
        return self.pin
