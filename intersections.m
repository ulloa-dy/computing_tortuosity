function [x,y] = intersections(a, b, h, k, phi, x0, y0)
    rot_mat = [cos(-phi), -sin(-phi);
        sin(-phi), cos(-phi)];
    x_og = x0;
    y_og = y0;
    rot_coords = rot_mat*[x0-h;y0-k];

    x0 = h+rot_coords(1);
    y0 = k+rot_coords(2);

    m = (a^2*(y0-k)/(b^2*(x0-h)));
    t = -x0*m + y0;
    a1 = 1/a^2 + m^2/b^2; 
    b1 = 2*(t-k)*m/(b^2) - 2*h/(a^2);
    c1 = h^2/a^2 + (t-k)^2/b^2 -1;
    
    r = roots([a1 b1 c1]);

    diff = abs(r-x0);

    [~,i] = max(diff);

    rot_mat = [cos(phi), -sin(phi);
                sin(phi), cos(phi)];
    x = r(i);
    y = m*x + t;

    rot_coords = rot_mat*[x-h;y-k];

    x = h+rot_coords(1);
    y = k+rot_coords(2);
    
    % for i = 1:length(r)
    %     if abs(r(i)-x0) > 1e-8
    %         rot_mat = [cos(phi), -sin(phi);
    %             sin(phi), cos(phi)];
    %         x = r(i);
    %         y = m*x + t;
    % 
    %         rot_coords = rot_mat*[x-h;y-k];
    % 
    %         x = h+rot_coords(1);
    %         y = k+rot_coords(2);
    %         break
    %     end
    % end

    plot([x_og,x],[y_og,y],'g')
end