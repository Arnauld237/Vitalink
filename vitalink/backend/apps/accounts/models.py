import uuid
from django.db import models
from django.contrib.auth.models import AbstractUser
from django.utils.translation import gettext_lazy as _


class User(AbstractUser):
    """Modèle utilisateur VitaLink."""
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    email = models.EmailField(unique=True)
    phone_number = models.CharField(_("Numéro de téléphone"), max_length=20, blank=True, null=True)
    display_name = models.CharField(_("Nom d'affichage"), max_length=150, blank=True)
    photo_url = models.URLField(_("URL de la photo"), blank=True, null=True)
    is_email_verified = models.BooleanField(default=False)
    
    ROLE_CHOICES = [
        ('patient', _('Patient')),
        ('agent_sante', _('Agent de santé')),
        ('admin', _('Administrateur')),
    ]
    role = models.CharField(_("Rôle"), max_length=20, choices=ROLE_CHOICES, default='patient')
    
    last_login_at = models.DateTimeField(_("Dernière connexion"), null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    USERNAME_FIELD = 'email'
    REQUIRED_FIELDS = ['username']

    class Meta:
        verbose_name = _("Utilisateur")
        verbose_name_plural = _("Utilisateurs")
        ordering = ['-date_joined']

    def __str__(self):
        return self.display_name or self.email or str(self.id)
