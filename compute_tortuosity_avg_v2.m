clc;
clear;

inDir = "G:\Shared drives\George Lab\Daisy Ulloa\tortuosity\tortuosity files\blue_mask"; % change to directory with masks

images = dir(fullfile(inDir,'*.png')); % only change '*.png' to correct image type

%enter number of points used to compute tortuosity
num_points = 100; 
% distance between slices
v_scale = 5/36; % thickness(microns)/ total number of slices
% how many pixels = 1 unit of measure (micron)
p_scale = 3.55; % from scale bar on zstack

% how many pixels between each slice
scale = v_scale * p_scale; 
%% code block, do not need to touch %
xs = zeros(num_points, length(images)); 
ys = zeros(num_points, length(images)); 
zs = 1:1:length(images);
zs = zs * scale;


% [h, k, a, b] = ellipse_dims(inDir);
% 
% x = h + a*cos(0:2*pi/1000:2*pi);
% y = k + b*sin(0:2*pi/1000:2*pi);

[h, k, a, b,phi] = ellipse_dims(inDir);

theta = linspace(0, 2*pi, 1000);

x = h + a * cos(theta) * cos(phi) - b * sin(theta) * sin(phi);
y = k + a * cos(theta) * sin(phi) + b * sin(theta) * cos(phi);

pts = interparc(num_points,x,y,'csape');
nor_pts = zeros(num_points, 2);
for i = 1:num_points
    [nor_pts(i,1),nor_pts(i,2)] = intersections(a,b,h,k,phi,pts(i,1), pts(i,2));
end

trigger = 0;
skip = [];
for l = 1:length(images)
    [~,name]=fileparts(images(l).name);
    image_loc = strcat(inDir,'/', images(l).name); 
    % open images and binarize
    bw = imread(image_loc);
    if ndims(bw) > 2 
        bw = rgb2gray(bw);
    end
    bw = imbinarize(bw);

    nz = nnz(bw); %white pixels
    if nz > (numel(bw)-nz) %if background is white
        bw = ~bw;
    end
    bw = blur(bw);
    
    %compute perimeter and find 
    bw = bwareafilt(bw, 1);
    boundary = bwboundaries(bw);
    % boundary = bwboundaries(bw);
    boundary = boundary{1}; % Rows (y) and Columns (x)
    
    s = regionprops(bw, 'Centroid');
    
    k1 = s.Centroid(2) - k;
    h1 = s.Centroid(1) - h;

    npts = pts; 
    nnor_pts = nor_pts; 

    npts = npts + [h1, k1];
    nnor_pts = nnor_pts + [h1, k1];
    for i = 1:length(pts)
        if ~ismember(i, skip)
            [xi, yi] = polyxpoly(boundary(:, 2), boundary(:, 1), [npts(i,1),nnor_pts(i,1)], [npts(i,2),nnor_pts(i,2)]);
            if isempty(xi)
                skip(end+1) = i; 
            else
                dist = pdist2([xi,yi], [npts(i,:)], 'euclidean');
                [~, idx] = min(dist);
                xs(i,l) = xi(idx);
                ys(i,l) = yi(idx);
            end
            % figure(2)
            % imshow(bw);
            % hold on;  
            %     plot([pts(i,1),h], [pts(i,2),k], 'g-', 'MarkerSize', 10, 'LineWidth', 0.5);
            %     plot(xi, yi, 'r.','MarkerSize', 10)
            %     plot(xs(i,l), ys(i,l), 'b.','MarkerSize', 10)
            % hold off; 
        end
    end

    if trigger == 0
        figure(1)
        % Display result
        imshow(bw); hold on;
        plot(x, y, 'b.', 'MarkerSize', 20, 'LineWidth', 2);
        plot(pts(:,1), pts(:,2), 'g.', 'MarkerSize', 20, 'LineWidth', 2);
        for i = 1:num_points
            plot([pts(i,1),nor_pts(i,1)], [pts(i,2),nor_pts(i,2)], 'r-', 'MarkerSize', 5, 'LineWidth', 0.5);
        end
        trigger = 1; 
    end
    figure(2)
    imshow(bw);
    hold on;  
        for i = 1:length(xs)
            plot(xs(:,l), ys(:,l), 'r.','MarkerSize', 5)
        end
    hold off; 
end


xs(skip,:) = [];
ys(skip,:) = [];
arc_dist = zeros(length(xs), 1); 
for l = 2:length(images)
    arc_dist = arc_dist + sqrt((xs(:,l) - xs(:,l-1)).^2 + (ys(:,l) - ys(:,l-1)).^2 + (zs(1,l) - zs(1,l-1)).^2);
end
straight_dist = sqrt((xs(:,1) - xs(:,length(images))).^2 + (ys(:,1) - ys(:,length(images))).^2 + (zs(1,1) - zs(1,length(images))).^2);
%%

outs = isoutlier(arc_dist, "quartiles");
arc_dist(outs) = [];
straight_dist(outs) = [];

xs(outs,:) = [];
ys(outs,:) = [];

zs_sq = ones(length(xs),1) .* zs; 

figure(3)
plot3(xs,ys, zs_sq, '-')
[m,n] = size(bw);
xlim([0 m])
ylim([0 n])

figure(4)
plot3(xs',ys', zs_sq', '-*')
xlim([0 m])
ylim([0 n])

model(inDir)

tort = arc_dist./straight_dist; 

fprintf("\n average tortuosity %f", mean(tort));
fprintf("\n median tortuosity %f", median(tort));
fprintf("\n")