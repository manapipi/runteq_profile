class VisibilitiesController < ApplicationController
  def update
    profile = current_user.profile
    return redirect_to(new_my_profile_path, status: :see_other) unless profile

    if profile.update(params.expect(profile: [ :visibility ]))
      redirect_to profile_path(profile), notice: t(".success.#{profile.visibility}"), status: :see_other
    else
      redirect_to profile_path(profile), alert: t(".failure"), status: :see_other
    end
  end
end
