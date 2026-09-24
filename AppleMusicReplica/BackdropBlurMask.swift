import Foundation

// Apple's variable-blur mask, extracted verbatim from the live backdrop engine.
//
// Source: MediaCoreUI.framework/Assets.car, image "variable-blur-mask"
// (RenditionName "blur-input-mask.png"), 196x241, Monochrome, gray gamma 2.2.
// The usable data is in the ALPHA channel: the RGB channel is all zeros. It is
// declared non-opaque, which is why the mask survives in alpha rather than as
// luminance.
//
// Why this exists: the live engine's Swift reflection table (__swift5_reflstr,
// 32806 bytes) names the blur state as
//     blur  blurLayer  blurRadius  blurredTexture  isBlurEnabled
//     topBlurLayer / topBlurMask      bottomBlurLayer / bottomBlurMask
//     firstBlurLayer / firstBlurMask  secondBlurLayer / secondBlurMask
// so the blur is a *masked* (variable) blur composited through named masks --
// not a single uniform radius. The 13 ivars of the old fallback-side
// `Calculator` (lfoBlur, goalBlurRadius, goalSaturationAmount, ...) are absent
// from this framework entirely, so this is the live mechanism, not that one.
// It is applied via the private
//     effectWithVariableBlurRadius:imageMask:scale:
// (the string is present in MediaCoreUI; also `effectWithBlurRadius:`,
// `blurRadius`, `_isTopGradientMaskVisible`, `showGradientMasks`).
//
// Measured mask shape: alpha 0 across the top, rising smoothly to 255 by
// y ~= 165/241; iso-lines are shallow arcs (the 128-crossing sits at y=81 at the
// left/right edges but y=104 at the centre) and it is left-right symmetric.
//
// Polarity: `imageMask` supplies the blur *radius* multiplier, so alpha is taken
// as the blur amount -- 0 = sharp at the top, 255 = full radius at the bottom.
// BackdropTuning.blurMaskInverted flips it if that reads wrong on device.
//
// Stored zlib-compressed as 8-bit (196*241 bytes) so the values are byte-exact.
enum BackdropBlurMask {
    static let width = 196
    static let height = 241

    /// Row-major 8-bit mask, width * height bytes.
    static var bytes: Data? {
        guard let compressed = Data(base64Encoded: base64, options: .ignoreUnknownCharacters)
        else { return nil }
        // See BackdropBlob: these blobs are zlib-wrapped, which NSData rejects.
        return BackdropBlob.inflate(compressed)
    }

    private static let base64 = """
        "eNrtmHm8juX2xn87c2UeMk8JEZkaZJ6KypgyS5F5HktShySKUCFDIkTGCpVZhBQqc4YilMZTptSpfuu61rqf53mnbfjUyT6f"
        "d/1xTvt93r2t731d17rv+/m//0v6lZCQkNT7Z/0PICRhioSEpA6RkJDkGRIi6n8AIelBJESvJA+QhCCCLV/BSnIQkQhJDiIa"
        "QhKDiI6QpChiIiQZiKgEyaQiIBIufwCHkMzVFUmDIhECD+LyNlQMEZInTx4bIuFyJ1AVkmvFgki4rLOcLIhgYlzGSkQTwRkp"
        "RYoUAYzL1k8xfKSNp9AKN9Rllu0YW4KPkDJlSsNIdjnGIqaLkhlBSlfnkeKfo0gUQSVIxVIpkicqRcI/ThAxUNVExpAqTIrL"
        "hCIhcR8pQqpUqVmkSBGUItk/D3FBBCmNgBQp/WgHx+w/RxHTRt40UhulTp0mTZorr7zSUaRwhgpS/BP7RXQNgggpUzgRAIAS"
        "lNSenyIcdcV/9cVBQiIA7mChPgKAEFzFAkVisfgvUiQkJJKDsGmkLrrqapZQQImLokj4LwBEJ/CCkJoiXJ2WZRSESOlvFv9l"
        "ipgEIcPIdrXUmmVBMAZAMBWmxAVTJPz9JgqesFOETKMr6aO06aTSp0+fLu3VpEhjFMLhnwWTJbJh/CUkUf9kVBMBIVVKE8EQ"
        "0qbPoJXODJWG2Q4XI0yNK/5CjETa9+7KyZM5E6UwF6VOfaW5SBQwhAyUIq1ACEXqNIE9L3lUiBh6/CVvfSMIKIJ3vIMEqa/U"
        "IIiPhCBjJq0MNJRm23dUyrDLxQVgXCBIrDfWV0QnSBEkEBelsSiLChkzZsqslTFjxgzp02ksQigCB5BIjISLf3+e2K9ckQhB"
        "6LnCt5GIkDlLlixZs2bNkjlTpow0VFoaKrhbJEqROMfFVAwAN4q8cXqlJSEdbJSBBAKQLVu2rFmyAIJS0FChFJGW+osxrrhY"
        "grSahIyZMwvBNaxs2bKoFMBImy5gKLfrRQypUIxLY4n4C94bO/9oGtyUdVtWH2mWhSDbNTlY2bNTC4mFUtBQooVOWjuB+HJg"
        "3CWLhXLJ3dtuHHKkSOkNU28WXW1ByJhZfJTtmmuyZ8+ZM2euXLlyZs9+DSEy01EBSwmFHUFSYUkCr3J8QSIViQUT/YtXuP79"
        "113eVd+GqRDoLDKCDHBRFrhICHLnzp0nT55cOXNmF0dlzZrZwp3eP0X5yUjlkhG2bSTCcd4K/IXkIW+LUnA/c8PUMxEQ0nMY"
        "Ichio5y5cudl5cmdO2cO1cKj8Cetn4xULhmhr9YujSRZZP/eTmA3/dQRQRYRsCOIBkKQHQS58+bTyisQQnHNNVkdRQafQvOd"
        "CEYox3lRwr6c/HwAHkE6IxAEEuTIlTtP3rz5pQoUKJA/X748uXMFKTIqRVovFyGW8jFic1xIJQ/r3wcwE+ktjZMonEBEkBwI"
        "QYFrWQWFIi8psjMXHLRuRvmW8seUqRGyAV4cSeB37GbmpVglwL/nEXCYYpxyQ6CLxEZ58uXLX6Dgtdddd13hwoWvK+Qockks"
        "JBcYUZlVC+SbWnDjc+daO6Gn9F51XqAqESvv92/L7/aCNGg/eDjFjmZbGqNsBIUAULRo0SLXFbq2YH5SMNzYLrLapLVtz9u/"
        "PTHcTSMIkvzCy/cO+k/p968SXOV2M+bYJLBxSoK8+fLnJ0ERAbheqkhhUBTIZ46SXJDCnaM0GV7C/YynThV82ZkiKMl5KmWK"
        "FCGvGlOntgSkCQDoJMLZ1KYpAIxARBAXFZb2ixcvfsMNNxQvVlQorvW0yGW5sCGlnkqXLgIjnCNl4B10rN6DlSrQv0XYIuDH"
        "GDmmBlltU+YwyqcuKnJ9seI3lChRomTJkiVuKH59UWqBEUVH5cxhjsoSpPAGVRiGBxKGEqu8b/vthwE4E1ECHUWcpp6LBKGI"
        "INxQomQp1o0lRQqPIj+2CzrK3zBsTCnG1b4aoSA+SVSc0Kepo/TvWchJkNFO1xymOUwDjNNCaqMbSt5YqnTp0mXLli1T6sYb"
        "S9xgFAXNUbmAwUMtMNyx1jxlpgro4YOEo6SK2rvXvr5rvCrUQuYhB6AxyKUA0KCw2qikAJQpV67czTfffFPZ0qKFUBQNaJE3"
        "j1DkyGE7BjEyZtRBpQcqk8Obu2wniBK70hi4/upVAQelt0s+55ClwGLAaWouKsoglCxVpmy5m2655ZZbb731lpvKlQEFpFAt"
        "dO/maVApgOE2DaXAex2LuZS99fRXNkya1KEP0uj3r9Rf9uyT3gapTlIe65yJckMDcVEhuggEN5YqVabcTTffWr58+QoVKpS/"
        "9WaPohgmbSHu3W5IQQ2OKT2eZ8rkXoa4mDsQleQqLytRyvuG331a95orgylgW4EB4HYgq5kPx6KC2NGYgxISBCW4rWLFipUr"
        "V65U4TZQIBeYUcW4X4ilCtBSmgyea8mRORjygCA+is8SWe4rV3vdp7PVtwT4CthmoLtB/oIFOYpMgxtLw0W3lq9QsVKVKlWq"
        "Vq1apXLFCuVvAUXp0qW8SYt4e2IETGWuyuTi4TvLSHyWaOW+47Vv/TuArM5CkCC3ERQwEzkXlXYaVKpctXr16jVq1KgOitvM"
        "UaTAjNJtzzC4f+fU01S2gK08ED2VpAtliVLuK977OWs/kxcBzFHzkI5S8ZCZSAAcgeRYCKpUrVajVq1at99+e60a1apWrlQR"
        "uShXzmZU8et11PIkFaoG5WDIZXJEgITARJb2nt5rn/1jAlkE/P7lhqkAJkHRYhoDzcGtt1UQDarVqHl77dq169SpU5sU6qhb"
        "XC5K8AhiGNy/PQy6yjiy4t+X+zkmr+4hGfzIm1PSB/7bX3qGVycoutcE6BSyEMBDejKV3UBjYNMUBFWUoM5dd91Vt27du+rc"
        "4SjgKNkvZEiVurFE8WLc9wqDghiYt+TgyxAHQmcxI5qSTCZNlNIn9noxi76hyxpoP4duBD4AznVFVAKcKkBw8y3l1UXVa95+"
        "R+07765Xr179+vXr3X2nUNQERaUKMqMk3mXdkCqu0Sjkxq2Tw/QgiA4sJcmSOaw0qiGVJYvfPl9waf/yRwWAF2RaSPfjIgJQ"
        "vDgASpdhDoSgcmUlqHPn3XXrN2zYsFGjRg3r170bWtSsbo661Q0pxZBo8KbkRZwc4SDQRFmMJlrp42zZfO+o//GKCOufN68C"
        "IASFqQBTUPJGk0CnKV0kBHfVrd+gUePGje+7777GjRp4WnBGwVK3uH2vZAmKIRgybjFvKQdmlYJgXimJj5ItwOOV+/wat/Zq"
        "npy6/Hl0BrF/ByApgIdwrjMT+QS1QdCw0T33NmnSpFmzZk0CFLVAUaWSoyirGPTU9UW4azAcBTisDISC5AywZPeJAhV4pM2z"
        "fSy/7mJ4P0EBcEEmQHEC6G4AE1WoWLlK1eqcRdSgYeP7mjRt3rx5y5YtW5ACjroTM4qWklF7m5ykZNgy3+IpjlubVDqrjMMU"
        "IUsuxyI0OaKV1zrWHu1rfvNrAvCXebssyq3AADhLYaLKVatWr1nLctCgoWjQtHnL1q1bt2nTplXL5k2b3HsPKOoKxR21GO/K"
        "4WIAw3Fw5CLm5ixmJMiSywPK6bftWtfe8/L1llt+W3+52ECA4g7AUiCnokoMMgjuurueR9DqfgF48MEHH7i/dcvm0OKehvXr"
        "yaStzWBUEwo5SWHY3iwYZUQNyoFjoeoBQZhzZy194SYw5FEgK36Az/O6F3P5+G6L7Xv98zDB/uVERICbPA9Vq16jlsagHpKs"
        "Gtzfpm27du3at2/frq1QtGhujqpXV4Oh+YanZOcDRlmHIbNOR24Rbh6F7C1VwYL5Ayixi9+SbxfkrxXiHsb20b8ngKdABdmQ"
        "HQFGUb0GTHKz5i1a3f/Ag+0e6tChQ+fOnTu0bwctWoHi3kYSbxm1d9ZmvqtVqYJjrTOVbn5yBYetihXjfQMgqkkhQ6EyUYsP"
        "C2rruvZe+wwApqiM0TJly8rdDAA4UVSuQgCNQb36De9hkluSoH2HTl26dOnWrVuXTh2Foo056t7GDRs0qAcKlwxTQzAYjjKl"
        "VA/ko5g6yyNRFlPG5An8wNbRPLqnd/BuqBjfrsBApTBF4SBTAB6SQVSj1h21RQLEoJEQNKWLQNCxU5duPXr06NmzZ3elgKNa"
        "tWgm8UYwuO/VxpiqUY1HQmJQDqeH5pwgSmL2Uhgr69mqcGG39Nq9te/6FwPRQTjSVcTVADHGZkAJ1ERNm7Vo2bqNadCte89e"
        "vXr17du3d88eoOjwUNsH2rTmkJJ4N2rYQPLNYVurppmqog5c5SiDc7qAMOio4pha1ytMrLreW3k0X4Ivh9A+JhD6x3kOd8uK"
        "yABCoADMsZiIMQBB24dI0KNn7779+vV7+OGH+/URiq5dOgsFLNWqpRNDKMRTEnCqgctSJbqqPDlMkNImiZirRAljYViiVHHt"
        "Ha3T+tq9tK/rLwJIBDBGqyADNWr6HhIJGosEEoPWbR4Ugo5K0KffAAF49NFHHxnQHxTdu4KircT7/lYtnBj0lGBgUMmNiXJ4"
        "HATByx0lgSiAIY0BeWWf4bFrXrpnfMX+6F/av40CwEHcCQigHkKOzUQg6NwVLhKCRwYOGjRo8ODBj4Gib+9eSoFg0FIqhk5b"
        "mOoOuqoa9aiMAy5AGHTNiKKU1tdufrFlKz4r7Zove5N1L/a5DTMUMwj9i4M8AEhAADORDNNOnZ0GQvDYE088MWTIkCeEYuCA"
        "/v1A0a2zxBtiCIZsGU3vUzXqYVCZHDWqV+ew0nzc5iTBiyphAQxwohaflSvHldfubfVl+YP931FHM0CAe+/jZoBJpDHo2r1H"
        "r959+w945NFBg5/419ChQ4cNGzb0X088Llo83L9fn149u3dnvNu15bBt0dxFo0E9k6M20iG+oiB0lpFAFIMRGq1yWu7Hm7V1"
        "9l7eukf7VTTAEgBJAATQEDeSOUQPCYCcKFSCrj16iIlA8NjjQjBs+PDhI0aMGA6KwYOEYkDfPr169ejWtQvFeICekoA3vY+m"
        "aoCMyyZeBzuHcNSoQRBGXUgqVlB/ASZm4TEmP5uvVEm75/JLAHA3lv7NQTKG7qWH5EwkEshu4MWg/8PiImgw7KmnR44c+eyz"
        "zz4zYvhTTw6BFgMflmD0gaWEAluGeApzSvc+kUMyDg7qQWPVhLWqk4T2IozygMgVf6ygjyrR99o8usfqw/8MwN1OAGSgqfNQ"
        "O/FQR5GgG0wko2ggNBgiGjw98tnRo0ePGTNmtFA8LRT/enzwoIESb1jKiQFPKUbTJk0oh5xFhAOCIOeYu4h6DaSkmrEIDKuS"
        "V/YBnuGNFpvH2tfU7mvXsf7lKOEL0LIVPAQFOnTsJBL0EAn6igSPDgLBk08NHyEEz40dO3bcuHFjxzw3ClrQUhKMRwb0kykl"
        "23fXzp06MBoYty1bUA7hwPUVIAwIrHXHHR4LZWFVCy/3QHrXl0L4NXSP+YP2df2lf7mYUQAdpADghty7T//+A0SCwY//a8jQ"
        "p54GwZixz7/44ovjx49/8fmxTguNNyxFMYAh09bUaN1KMw4OAWnY0CkiJExJbbKQBi4LL3yM91lonS+F4H26p36DBrb+NkVb"
        "WQYeIgA91KevzlKLwYhnRoHghfETJ06cNGnSxAlC8dzoUc+MfHr4U0NhKUtG717YM7p0xqCSLVyy0RobR/PmTQki1yYEHYpQ"
        "k7vAApzaihNe+FhMj9KXQvpahct/D9qX/pu1aNHKFBALcQ51704PIQWDBsNEEgMjeHH8xEmTJ0+eOnXqFFC8MG7Mc6OfHcl4"
        "Q4xBgtG/X19u4N14EKEcwgE9BKRZU1PkHhlZDckCe9WFMHcDKLLwwG9d156L79qXk4RcLNm/Wki2gp7cCziIxERDJQYI8nNj"
        "xj3/4oSXJk2eOm3atOnTp7/y8pTJEyeOfwGWGvXsiKeHDxNPiRiDuGcIBrMhGMphvhIQOEsGryjSuLGyKI0UtQmvBuyb74Ok"
        "dyl6R7pn+7r8MJD13607U9yPAPCQSKAmeg4mmjBx8pSp06bPmDFj5syZM4Ri6uSXTIxRz1q+EfBBOIYQQ9QAh4S8/UMqCJ2l"
        "UW8mKWlCexmN8EQpfM7OZeWx9NJ9czE/27//gQceaIv+26N/E6CPKfDYY4jxk8yxmEgkGC8aTHn5lekzZs6aNWvOnDmzZ746"
        "/ZVpU0jx/DhJhlCYp5hwwZCISzhUjk6dOnWQC6xwAES8RZAWzYkiBmsKnibgCa378Kk8bdpMm/e6F/eIfdo+9BACoBEOAHCS"
        "ioewnT3z7Cg10URHMPu1uXPnzps3b+6c2bNenfHKtKmTJ700AVNqLMSQaIinmPBBAwd6rurRXUHEWHCWT9KaqrRUHFSz0NIP"
        "5WlLtC7Gv1+6f4Dmwep3kF1Y2pf11/77GQBSzBCoBGIixGDKVCF4ddbsOXNfnz9//sKFC+fPe50U06e9PHUSxZAx5TwFjCce"
        "15PIAMehMRdFOpq12gJFWe5vDRxH5ApNt2bfaB0rj6VvJ+3Lpb5jR1n+ruL/7j3Zv0YAAhBgmAMYM+4FmAgxeGXGqzNJsHDx"
        "4sVvvPHGooULhOK12RoMTCluGcDAtEXCYarHQjgIotYSEEERFsLIMcuqTaC8D7V1+W57WXu23xmX+u7if13/fgMIIDuZhFh2"
        "AjnSjWSMNccvTZ76shDMnPXanLnzFixc9Mabb765ZMmSt95YtEgo5r6mwXh5shNjDDcNqsGBK66Sw8jD2AH79QmAdO3ClHSk"
        "v9qTRlwWWQ8FW+/E6GL1e7D93rL8/bELQAAF4BhiCDCITAKLwZzX580HwZKlS5e+8847y5a+9ebiRQvnv45gzKSlNOAvMOGa"
        "DeEYohzYOggiivRG0okiLIQRi4GnEwODZkmG/+en8rSLto6lxxsJ6R6r31+XP9j/cAMYM3YcFZjkJJAgz5u/YNHiN95asuxt"
        "AVi+fPm7b4OClporlppFMaZOeQme8jBk23iKtgIHhi5y/rBw9BNvYWj1UlkIAxytLl20ZRafdEfvWHlpnt7vz/blJCcjFP1j"
        "BjkBRhPgxQnYzaa8zBTQRJTgraXL3n53+YoVK1atWrVy+bvU4o3FiLdOqekcUxqNcTQV1Hh6uIzcoUM5dGGsR6kIJenXt6/k"
        "pHdv0ihPTyrUw/0H2sabFCx8HzSviy+rPxD9S/uy/pIAEWCEAYzlGJrwknpIJRATMQaiwTtCsHLNmjVr165dsxoUby9bIhSe"
        "GIiGeUrVUI5nyIFpRRAlGSiakEVgIAx4RJywwodonAuP3h9R7zym7at/nIFEAJ2jsJAC6CByJlr6thCsXLV67bp169avX/+e"
        "UKxaQUsBY+ECJEMxpk0TDOMYN9bpQUGGDYMiRgIUYyGN4Gj1R7kf8ABfkIV/lEs/+PHHH2f3Q598Eu3LQYL9Pzd2nPQvJzoZ"
        "Q7AQPcQULFy0eDFN9I5IsHrN2nXrN2zYsHHjxveVgmIsNTGI8RoSzmxgUo2HHuAwY42Qm6ySSEiIIixC8xh5rAay3E+wvCw7"
        "e0fz7B6LP9yW360/hpAqMG2abGYyh2Q/ZgoowduUYM3a99Zv2Lhp06bNmzdv2rhh/Xvr1q5ZtXIFLLVUhi0xfFMJxuTJyiG2"
        "Goe7n3CoIvAWhi/sNYQwxDEir/gJnmHdxfZYeuke43/EyJFYfpmgY+ROpv1PpIOmaYpnz8EkXSDbGScRUiAmEg3e37hp8wcf"
        "fPDhhx9uEYr3N6xfZ5ZCMnRMMeHYNYAxTU63OIxMkJnLfKggEhGEHSiSEynQoIaEFz+Vp/gSJJTf0e7pHrTv1l8jIAKohQiw"
        "aJF4aMnSZe84E723gQRbBGDbtm1bP9zywWZaah0s5YkBDF+NGeSQeIgeE+GrF56Hs8YgI6NG4dUC/DXCcCBOWA13jY/A2HmG"
        "Sz9au/faV/+w/+navwIsDgCsAsB6IQDAR1u3b9/+8ccfb9+29SOhgBjviaeQjOWep3gQmTtH5RAOmblTKQgUQULEW2OZEjmb"
        "kAXKiMus0LArNi4F20vvY7D2455Heiewfel/CvwznUdqCgALuRDIXqYpUAm2bPlo67btH3/K+oQUH37wQSAZK21OiRqLPVdh"
        "/xMOCKIgkyZOnICsUxSgQBfijHY1Cott9Zx2joWXlWfz48dPoHnoHkwgudNo/8jwgoWaAQBIClZZCtREJPjk0507d+7atWuH"
        "YXxoYiAZsmescKZixDGqdFbNUkHEWC+DZBK8RRSygEakQY0NFj95HiWu0d5d92z/Zbb/6syZs9n/6/MXiACLqcAyBVi9es06"
        "pOB9puCjbdtJIP3v2rNnz+7dggEKYmwSMYChagADHG8qxzz1lQciJB6K2GviROJMIBGY/OIHfMQvsXdc5rn42v4stC/bGPtf"
        "zAhgK+NuLBYSBXQQbXES7Ni5a/eevXv37tu3b69g7CTFdrHUFsGAGMBYvYoRVznepK0WzhdfmbEIot4SEqBMEYfBYwCKKHyM"
        "zsX1bN7vHu6RASrLP28e118MBAH0PIQUa4w3mQRKsAsE+z777LP9+/d/BoxdOwVD8y3DdrPMKcXgpMLAlYlLjkVyUJd8yPWP"
        "ioBEUBATlQU8U7Wm+KUfoG8UepfBI0Xvv8bll/zKJob+33zrLfSvU4jHCc4hBdi6FQCiwe49IJD+9x86dOjg/s8+27d39+7d"
        "Oy3g2z7aYtGQQUUMjCpyqB5qrAXzJSKvz4Umr80WFoGZoTVd6xW/7BN7PhMrD+u8xsWX8Ynxw/bftPV/990VKzmFAPD+RvXQ"
        "h/CQmWg3JNh/8ODnn3/+xRdffH7owAGKsXvXLvXUtq1Qgxg6b9eoHMvNVwIiAeHgXUBvEWWOwoBGcKLULDY+Wxdemte1x/SR"
        "/tE+AywJ1p0YGRABvL3MYrxj506kYN/+/QcOHiLA4cOHv/j880MHD8BTe/fshqc+sYADY/Om9xkO7OKrdeaqIEuXmCTQRFgE"
        "RhymOASKKHw+F1+Yp61r77wOv4X4on30vxIGwkamDrIUU4JPd2iO94mJlED6P/zll18eMYyD+xHw3R6GZgMYIsd6yEE9fEEE"
        "BKNXSUQVg2EhMWHlHi1E73QO114WH+275Zf2EWEMIQNABrbJXvzJDkzS3QZw8NAhITjy5VGrI0cOw1LmqT2qhpjKIg5X6awy"
        "EHCsQNKFhCEBisBILbZaFFnukXaOpaf1cZvkdWzlStoH6+8JIA7aCguZArv3MsYHVYIjXwrBca1jx5wYB+EpnbaSDST8YzHV"
        "R+DYTA4BIQedBZLlyz0U1WUJcYwoWK7vJbjGL1tmznl3uSz+Slt+5FfaZ4TlLOEAPhEFHIBIcAAKCMGRo0ePHf9K6mupr44f"
        "O3pUMJjvIMbOHaKGZpy2gq+QDyiChKyBJAiJlLRjMFoACqll7sk772jzK7j2Zp61bH8DzxFynhYDWQQY4p0A2EuAgwSAiY4d"
        "O34c7X99Qurrr746TgznKcGQrUMSjnDwKMKQq69oLFMEJEwJVDEYSAN1Iko/Z+PS+SoMHjQP86h7NtI/AQNhH9ghAnAv2y+T"
        "9JB66AgIjh8XAU58I/Wt1DcnnBhH/YAf4K6xx4XD5zCQzQSBJkRZR11WryYNiaLUana+GvrhHuyap3l4m9miAcY+zH0MDsIc"
        "xSA9oClmjI/BRBDg22+/++6777///jvF+ErVEE+pqVQNcRVGVYBju0sIQDZvREiAsgE3c8NZ62qNlvuRqNq5Godrv5nmsfZ5"
        "HRAARHgXtmKG2HYCBThqABAA/X//ww8/AOM7oRA1BOMYTQVPAUP3DeHYQ5AdOq22b9+uigiJpWQTEm/KAEfrPS33ozxi41z3"
        "Tdo8b2LSPVYft5lPrX1df/YPAKb4S4SABCdOAEAIfvhRSzAEAhQnlELVMI4DwPgMGHu4dwAEJLAWw+6xQBfjEaNF1iZrXFvf"
        "wuY/Uu+Y+wP92ww6oBn44ogCHA+RQAT48d9apKAWKsZxEwPZsHA4OUwPOgsji6IYiaAQhjhWm13LWnxqvbvm6R2YB/ZH/3u0"
        "fyTALESAoyEApgH7/0lKMcxS33yjnrJ5CzVcyDGs9lnOd3mKfKIohNmGvshj9SHL+3Eryzr/mM0H21f/qAAH3WGIU8gDwCBy"
        "AD+i/Z+1SPFvR2EYIRx+PDySvXp78lnEX6RRbVyJ37b5P31snXPlYZydrnmve22fCTh8WLfiYzZHT3zjJBATqQA//3zy5MlT"
        "p06dPCkc6qkfkQwvGy7iQT3IoQlRb+3hLuJYQKOX9CilT3Zo6zz7oPlA+17/X1j/TgDfQt9/94NZyOv/1OnTpx2Gecqy4SJu"
        "6dB4KIiQMOmqCEgMhSyKE6P4eDcLvVv31j5XX/s/rP3bPqBjiCnWEPzkK3DayqP4KZBwuuqEuspGrh1ygUFJqMh+hQENcQgU"
        "q/QL+7zO97N7tG/9cwAB4NhxHoZ4kPjW5ugPgRA4gDNWRnESFL4axDBXaToM5IgmxBQRdwFGcT7T2he97KnX+cGDgeYPM71u"
        "+c1AjIBuxaEAHsFZllIExPhJo6EZ11F14usgBwNiIE4UoBiMUye87CF7R/O6delFzNpnfp1/GAEq4Oao85ASoHEA/II6G6Dw"
        "PIVJ5bLhcxDEJd1IlOWLANDB6MUld41b87b6ugPb8uv6WwSowL8dQFCCM9a+lVEQ45TnKakfXDioRySIsnzpJf6C6vBhGztf"
        "6jXsmO8e+t8M9F1wKw4FIIG0zebPnTvnKM6elUenTwX0cNs4TyNyNnQ5N2d99ZWxBGFUHCeQV+5D+47X+3Fde73InND5wwB8"
        "973bxwJz9OSp06ew2BIAJ4EA/Prrr+ccB7Jx2rnKs9VPbudAPlzQSeKj2HXwmIcTQAr0fNRb9cjmT5h5zP6u/6CB1EGnz1oG"
        "0Df6t3IYFvHT4Riacts8bBv81jQJqhIEOh5Sx9wH3te+/jq0+2+9+fODW389SQQBAiH2CX777TePIojhpYMYLh/G4RRxJCaL"
        "heXrMKbQpl3j2vs3zjte+/76mwAO4LQBnI0AYIVS/GIUzlQhckQBCaJ4NDHLfe1bt/T0Tsjym4GCAGeCEvgm+i1Yv4aJoZPq"
        "zOlQVwVA3OxVlCBLkCe0vMe68IHmvWuAW3/27x0lzoRNoSDAf1yFihGC4YUDHM5XARAjURRjOU8Feg90z/b1KH1K19856Iw3"
        "hAIe+jXYv0+hIAFPwVZnMKyIIf9z0lBOBkF+DC2PJ1qpYQIVbN+t/UnMdxUArg5R4By7DwX4/fffIzF8krNnNeUcur61FOTk"
        "z56/QpQJp4po2WvbLfxJ1747h8q/5QX4rDYfWP8Awe9excbwUm45P3PaBzGSkz+HsITxBCvwDfudYPde+2eCEyhkH/gtFkBs"
        "iiDGL2djgDgSjyUSKdh0sHWv+8j2g/2HKhCLIBrG+TjOnA4hCcJEQwp76P3S6WD7If0nChCV4EIxwkAcSZAlGlCg65Dew7oP"
        "GUDh/UcD+MNVFIrQketxnPsl5LTrkQRYogGF9x1sPvwIbe17J6Hfwofo71EIwjFCSEJ2wXPnwhXxUc6GXKhiVXDJ+R+BPxPo"
        "/1xwD/5PDP/8EbWiY/zHGHxNfg1VxPVwNrTOBCrs0dngb+qfCj2E/mYM0Zc/RvtR9Ygix2+hh91z0Sz2SyRStOe/BP9AoP3z"
        "CfDHBdTvickRQRKCEgsnVueh3Udt/xIAEk9HTJAoLOep0F8O/tmY/ccC+PPPPy8E4/f/xAIJR0kEKNoXQ4/PifT/e8z+/bow"
        "ScJgInhissX+WvgfjNi0/riA7i8aIxIkKst5GKL8jQttPxZA4hjRQKKRJC5O7F+Idmi4JIDzYfyR+AHlkir6n0ykhz8vtP64"
        "aJCLpIn9N/74K/q/AIzESS61zvMv/nlpdbEbyd/U/aW2f5Ewf0vrf1HzFyXKX1l//o2VxNv/+0n+/CcqSTf/l7D8eVlXkmw6"
        "XvGKV7ziFa94xSte8YpXvOIVr3jFK17xile84hWveMUrXvGKV7ziFa94xSte8YpXvOIVr3jFK17xile84hWveMUrXvGKV7zi"
        "Fa94XWT9P1Fx0X8="
"""
}
