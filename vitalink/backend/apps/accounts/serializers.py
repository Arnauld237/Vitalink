from rest_framework import serializers
from django.contrib.auth import get_user_model, authenticate
from django.utils.translation import gettext_lazy as _

User = get_user_model()


class UserSerializer(serializers.ModelSerializer):
    """Sérialiseur pour le modèle User."""
    
    class Meta:
        model = User
        fields = [
            'id', 'email', 'phone_number', 'display_name', 'photo_url',
            'is_email_verified', 'role', 'last_login_at', 'created_at',
        ]
        read_only_fields = ['id', 'is_email_verified', 'last_login_at', 'created_at']


class RegisterSerializer(serializers.ModelSerializer):
    """Sérialiseur pour l'inscription."""

    password = serializers.CharField(write_only=True, min_length=6)
    password_confirm = serializers.CharField(write_only=True, required=False)

    class Meta:
        model = User
        fields = ['email', 'password', 'password_confirm', 'display_name', 'phone_number']

    def validate(self, attrs):
        password = attrs.get('password')
        password_confirm = attrs.pop('password_confirm', None)
        if password_confirm is not None and password != password_confirm:
            raise serializers.ValidationError(_("Les mots de passe ne correspondent pas"))
        return attrs

    def create(self, validated_data):
        password = validated_data.pop('password')
        validated_data.pop('password_confirm', None)
        # Utiliser l'email comme username s'il n'est pas fourni
        if 'username' not in validated_data or not validated_data.get('username'):
            validated_data['username'] = validated_data.get('email')
        user = User(**validated_data)
        user.set_password(password)
        user.save()
        return user


class LoginSerializer(serializers.Serializer):
    """Sérialiseur pour la connexion."""
    
    email = serializers.EmailField()
    password = serializers.CharField()

    def validate(self, attrs):
        user = authenticate(
            request=self.context.get('request'),
            email=attrs['email'],
            password=attrs['password'],
        )
        if not user:
            raise serializers.ValidationError(_("Email ou mot de passe incorrect"))
        attrs['user'] = user
        return attrs
