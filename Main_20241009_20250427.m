clc;clear
%% 模型初始参数
Mesh_x=300;%X方向上的网格数
Mesh_y=300;%Y方向上的网格数

Value_gas=0;%瓦斯气体的数值
Value_soil=5;%砂颗粒的数值
Value_qiao=3; %液桥单元的数值，计算用，错开已有数值
Value_bound=3;%边界单元的数值 *****边界水会覆盖液桥水
Value_big=3;% 大颗粒水合物数值
Value_free=3;% 自由水数值


Content_soil=0.2;%土颗粒的含量
Content_qiao_hydrate=0.1;%孔隙中（1-Content_soil）水合物的含量
Content_bound_hydrate=0.2;%孔隙中（1-Content_soil）水合物的含量
Content_free_hydrate=0.1;%自由水合物分布比例
Content_big_hydrate=0.1;% 大颗粒水合物含量  

% 土颗粒生长模型参数
Soil_core=0.008; %固相内核的生成概率 9
Soil_15=0.5; %生长方向1的生成概率 10
Soil_26=0.5; %生长方向1的生成概率 11
Soil_37=0.5; %生长方向1的生成概率 12
Soil_48=0.5; %生长方向1的生成概率 13

% 边界水合物生长模型参数
Hydrate_bound_15=0.5; %生长方向1的生成概率 10
Hydrate_bound_26=0.5; %生长方向1的生成概率 11
Hydrate_bound_37=0.5; %生长方向1的生成概率 12
Hydrate_bound_48=0.5; %生长方向1的生成概率 13

% 块体水合物生长模型参数
Hydrate_big_core=0.008; %固相内核的生成概率 9
Hydrate_big_15=0.5; %生长方向1的生成概率 10
Hydrate_big_26=0.5; %生长方向1的生成概率 11
Hydrate_big_37=0.5; %生长方向1的生成概率 12
Hydrate_big_48=0.5; %生长方向1的生成概率 13




Name_file = 'D:\huang\test-';%文件保存的位置

%% 网格初始化处理
Mesh_x=Mesh_x+4;
Mesh_y=Mesh_y+4;

%% 甲烷气参数初始化
Mesh=zeros(Mesh_x,Mesh_y);
for i=1:Mesh_x
    for j=1:Mesh_y
        Mesh(i,j)=Value_gas; %瓦斯参数赋值
    end
end

%% 土颗粒生成



% 打乱检索顺序
Num=1;
for i=1:Mesh_x
    for j=1:Mesh_y
        Total_order(Num,1)=i;
        Total_order(Num,2)=j;
        Num=Num+1;
    end    
end

% 打乱总体矩阵
rowrank=randperm(size(Total_order,1));
Total_rand=Total_order(rowrank,:);

% 创建土颗粒核心
Num_soil=0;
for i=1:size(Total_rand,1)
    if rand()< Soil_core
        Num_soil= Num_soil+1;
        Mesh(Total_rand(i,1),Total_rand(i,2))=Value_soil;
        Record_soil(Num_soil,1)=Total_rand(i,1);
        Record_soil(Num_soil,2)=Total_rand(i,2);
    end
end

Need_soil=Content_soil*Mesh_x*Mesh_y; % 需要的土颗粒总数

% 打乱核心记录矩阵
  rowrank=randperm(size(Record_soil,1));
  Linshi=Record_soil(rowrank,:);
  Record_soil=Linshi;

 % 土颗粒生长
while Num_soil<Need_soil
  for index_solid=1:Num_soil
        index_i= Record_soil(index_solid,1);
        index_j= Record_soil(index_solid,2);
 % 固相内核向上边生长, 图1 中右1 方向
        if  Num_soil < Need_soil
            if index_j < Mesh_y
                i= index_i; j = index_j + 1; % right 1
                if (Mesh(i,j)== Value_gas & rand()< Soil_15)
                    Num_soil=Num_soil+1;
                    Mesh(i,j)=Value_soil;
                    Record_soil(Num_soil,1)=i;
                    Record_soil(Num_soil,2)=j;
                end
            end
        end
        % 固相内核向上边生长, 图1 中右2 方向
        if  Num_soil<Need_soil
            if index_i>1
                i= index_i-1; j = index_j ; %  1
                if (Mesh(i,j)== Value_gas & rand()< Soil_26)
                    Num_soil=Num_soil+1;
                    Mesh(i,j)=Value_soil;
                    Record_soil(Num_soil,1)=i;
                    Record_soil(Num_soil,2)=j;
                end
            end
        end
        % 固相内核向左边生长, 图1 中右3 方向
        if  Num_soil<Need_soil
            if index_j>1
                i= index_i; j = index_j - 1; % 3
                if (Mesh(i,j)== Value_gas & rand()<Soil_37)
                    Num_soil=Num_soil+1;
                    Mesh(i,j)=Value_soil;
                    Record_soil(Num_soil,1)=i;
                    Record_soil(Num_soil,2)=j;
                end
            end
        end
        % 固相内核向下边生长, 图1 中右4 方向
        if  Num_soil<Need_soil
            if index_i< Mesh_x
                i= index_i+1; j = index_j; % 4
                if (Mesh(i,j)== Value_gas & rand()<Soil_48)
                    Num_soil=Num_soil+1;
                    Mesh(i,j)=Value_soil;
                    Record_soil(Num_soil,1)=i;
                    Record_soil(Num_soil,2)=j;
                end
            end
        end
        % 固相内核向右上边生长, 图1 中右5 方向
        if  Num_soil<Need_soil
            if index_i>1 & index_j<Mesh_y
                i= index_i-1; j = index_j + 1; % 5
                if (Mesh(i,j)== Value_gas & rand()<Soil_15)
                    Num_soil=Num_soil+1;
                    Mesh(i,j)=Value_soil;
                    Record_soil(Num_soil,1)=i;
                    Record_soil(Num_soil,2)=j;
                end
            end
        end
        % 固相内核向左上边生长, 图1 中右6 方向
        if  Num_soil<Need_soil
            if index_i>1 & index_j>1
                i= index_i-1; j = index_j - 1; % 6
                if (Mesh(i,j)== Value_gas & rand()<Soil_26)
                    Num_soil=Num_soil+1;
                    Mesh(i,j)=Value_soil;
                    Record_soil(Num_soil,1)=i;
                    Record_soil(Num_soil,2)=j;
                end
            end
        end
        % 固相内核向左下边生长, 图1 中右7 方向
        if  Num_soil<Need_soil
            if index_i<Mesh_x & index_j>1
                i= index_i+1; j = index_j - 1; % 7
                if (Mesh(i,j)== Value_gas & rand()<Soil_37)
                    Num_soil=Num_soil+1;
                    Mesh(i,j)=Value_soil;
                    Record_soil(Num_soil,1)=i;
                    Record_soil(Num_soil,2)=j;
                end
            end
        end
        % 固相内核向右下边生长, 图1 中右8 方向
        if  Num_soil<Need_soil
            if index_i<Mesh_x & index_j<Mesh_y
                i= index_i+1; j = index_j + 1; % 8
                if (Mesh(i,j)== Value_gas & rand()<Soil_48)
                    Num_soil=Num_soil+1;
                    Mesh(i,j)=Value_soil;
                    Record_soil(Num_soil,1)=i;
                    Record_soil(Num_soil,2)=j;
                end
            end
        end
  end
end

%% 液桥/边界单元寻找-传热温度

% 有限元计算温度场
% 参数设置

    alpha = 1; % 热扩散系数
    Tmax = 100; % 最大温度
    Tmin = 0; % 最小温度
    %Qiao_low=Qiao_low-err_qiao_hydrate;

    timeSteps = 100; % 时间步数
    dt = 0.1; % 时间步长
    
    dx=1;
    dy=1;
    T_mesh=Mesh;
    % 初始化温度矩阵
    T_mesh(T_mesh==Value_gas)=Tmin;

    % 设置内部温度
    T_mesh(T_mesh==Value_soil)=Tmax;

    % 进行传热数值仿真
    for n = 1:timeSteps
        % 更新内部节点温度
        for i = 2:size(T_mesh,1)-1
            for j = 2:size(T_mesh,2)-1
                if T_mesh(i,j)== Tmax % 消除对初始影响
                else
                T_mesh(i,j) = T_mesh(i,j) + alpha*dt*( (T_mesh(i+1,j) - 2*T_mesh(i,j) + T_mesh(i-1,j))/(dx*dx) + (T_mesh(i,j+1) - 2*T_mesh(i,j) + T_mesh(i,j-1))/(dy*dy) );
                end
            end
        end
    end
    
% 挑选出液桥水合物
Need_qiao_hydrate= (Mesh_x*Mesh_x-Num_soil)* Content_qiao_hydrate;% 需要的液桥水合物的总数
Num_qiao_hydrate=0; %液桥水合物数量初始值
Qiao_low=0.99; %边界的温度下限
Qiao_high=0.99; %温度上限


while Need_qiao_hydrate > Num_qiao_hydrate
    
    % 依据温度值确定
    Qiao_low=Qiao_low-0.002; % 逼近误差
    Temperature_qiao_low=Qiao_low*Tmax;
    Temperature_qiao_high=Qiao_high*Tmax;
    
    Num_qiao=0;
    for i=1:size(Mesh,1)
        for j=1:size(Mesh,2)
            if T_mesh(i,j)< Temperature_qiao_high & T_mesh(i,j)>Temperature_qiao_low
                Num_qiao=Num_qiao+1;  
                Mesh(i,j)= Value_qiao;
            end
        end
    end
    Num_qiao_hydrate=Num_qiao;
end


%% 边界水合物生成

Need_bound_hydrate=(Mesh_x*Mesh_x-Num_soil)* Content_bound_hydrate;

% 寻找所有的第一层边界水合物
Num_bound_hydrate=0;
for i=2:size(Mesh,1)-1
    for j=2:size(Mesh,2)-1
          if Mesh(i,j)== Value_gas
                if Mesh(i+1,j)== Value_soil | Mesh(i-1,j)== Value_soil | Mesh(i+1,j+1)== Value_soil | Mesh(i+1,j-1)== Value_soil | Mesh(i-1,j+1)== Value_soil | Mesh(i-1,j-1)== Value_soil | Mesh(i,j+1)== Value_soil | Mesh(i,j-1)== Value_soil
                   Num_bound_hydrate=Num_bound_hydrate+1;
                   Record_bound_hydrate(Num_bound_hydrate,1)=i;
                   Record_bound_hydrate(Num_bound_hydrate,2)=j;
                end
          end
    end
end

for i=1:Num_bound_hydrate
    Mesh(Record_bound_hydrate(i,1),Record_bound_hydrate(i,2))=Value_bound;
end
% for i=1:Num_bound_hydrate
%     Mesh(Record_bound_hydrate(i,1),Record_bound_hydrate(i,2))=Value_hydrate;
% end

% 打乱水内核的编码顺序
  rowrank=randperm(size(Record_bound_hydrate,1));
  Linshi=Record_bound_hydrate(rowrank,:);
  Record_bound_hydrate=Linshi;



  
  if Need_bound_hydrate <= Num_bound_hydrate %判断第一层边界水是否足够
      for i=1:Need_bound_hydrate
          Mesh(Record_bound_hydrate(i,1),Record_bound_hydrate(i,2))= Value_bound;
      end
  else %第一层边界水不够之后的处理方法
%       % 周边水合物增长
%       Need_bound_hydrate_add= Need_bound_hydrate-Num_bound_hydrate; % 计算出还欠缺的水
%       Num_bound_hydrate_add=0;
      
      % 再次打乱水内核的编码顺序
        rowrank=randperm(size(Record_bound_hydrate,1));
        Linshi=Record_bound_hydrate(rowrank,:);
        Record_bound_hydrate=Linshi;
        
           while Num_bound_hydrate < Need_bound_hydrate
                  for index_solid=1:Num_bound_hydrate
                        index_i= Record_bound_hydrate(index_solid,1);
                        index_j= Record_bound_hydrate(index_solid,2);
                 % 固相内核向上边生长, 图1 中右1 方向
                        if  Num_bound_hydrate < Need_bound_hydrate
                            if index_j < Mesh_y
                                i= index_i; j = index_j + 1; % right 1
                                if (Mesh(i,j)== Value_gas & rand()< Hydrate_bound_15)
                                    Num_bound_hydrate=Num_bound_hydrate+1;
                                    Mesh(i,j)=Value_bound;
                                    Record_bound_hydrate(Num_bound_hydrate,1)=i;
                                    Record_bound_hydrate(Num_bound_hydrate,2)=j;
                                end
                            end
                        end
                        % 固相内核向上边生长, 图1 中右2 方向
                        if  Num_bound_hydrate < Need_bound_hydrate
                            if index_i>1
                                i= index_i-1; j = index_j ; %  1
                                if (Mesh(i,j)== Value_gas & rand()< Hydrate_bound_26)
                                    Num_bound_hydrate=Num_bound_hydrate+1;
                                    Mesh(i,j)=Value_bound;
                                    Record_bound_hydrate(Num_bound_hydrate,1)=i;
                                    Record_bound_hydrate(Num_bound_hydrate,2)=j;
                                end
                            end
                        end
                        % 固相内核向左边生长, 图1 中右3 方向
                        if  Num_bound_hydrate < Need_bound_hydrate
                            if index_j>1
                                i= index_i; j = index_j - 1; % 3
                                if (Mesh(i,j)== Value_gas & rand()<Hydrate_bound_37)
                                   Num_bound_hydrate=Num_bound_hydrate+1;
                                    Mesh(i,j)=Value_bound;
                                    Record_bound_hydrate(Num_bound_hydrate,1)=i;
                                    Record_bound_hydrate(Num_bound_hydrate,2)=j;
                                end
                            end
                        end
                        % 固相内核向下边生长, 图1 中右4 方向
                        if  Num_bound_hydrate < Need_bound_hydrate
                            if index_i< Mesh_x
                                i= index_i+1; j = index_j; % 4
                                if (Mesh(i,j)== Value_gas & rand()<Hydrate_bound_48)
                                    Num_bound_hydrate=Num_bound_hydrate+1;
                                    Mesh(i,j)=Value_bound;
                                    Record_bound_hydrate(Num_bound_hydrate,1)=i;
                                    Record_bound_hydrate(Num_bound_hydrate,2)=j;
                                end
                            end
                        end
                        % 固相内核向右上边生长, 图1 中右5 方向
                        if  Num_bound_hydrate < Need_bound_hydrate
                            if index_i>1 & index_j<Mesh_y
                                i= index_i-1; j = index_j + 1; % 5
                                if (Mesh(i,j)== Value_gas & rand()<Hydrate_bound_15)
                                    Num_bound_hydrate=Num_bound_hydrate+1;
                                    Mesh(i,j)=Value_bound;
                                    Record_bound_hydrate(Num_bound_hydrate,1)=i;
                                    Record_bound_hydrate(Num_bound_hydrate,2)=j;
                                end
                            end
                        end
                        % 固相内核向左上边生长, 图1 中右6 方向
                        if  Num_bound_hydrate < Need_bound_hydrate
                            if index_i>1 & index_j>1
                                i= index_i-1; j = index_j - 1; % 6
                                if (Mesh(i,j)== Value_gas & rand()<Hydrate_bound_26)
                                    Num_bound_hydrate=Num_bound_hydrate+1;
                                    Mesh(i,j)=Value_bound;
                                    Record_bound_hydrate(Num_bound_hydrate,1)=i;
                                    Record_bound_hydrate(Num_bound_hydrate,2)=j;
                                end
                            end
                        end
                        % 固相内核向左下边生长, 图1 中右7 方向
                        if  Num_bound_hydrate < Need_bound_hydrate
                            if index_i<Mesh_x & index_j>1
                                i= index_i+1; j = index_j - 1; % 7
                                if (Mesh(i,j)== Value_gas & rand()<Hydrate_bound_37)
                                    Num_bound_hydrate=Num_bound_hydrate+1;
                                    Mesh(i,j)=Value_bound;
                                    Record_bound_hydrate(Num_bound_hydrate,1)=i;
                                    Record_bound_hydrate(Num_bound_hydrate,2)=j;
                                end
                            end
                        end
                        % 固相内核向右下边生长, 图1 中右8 方向
                        if  Num_bound_hydrate < Need_bound_hydrate
                            if index_i<Mesh_x & index_j<Mesh_y
                                i= index_i+1; j = index_j + 1; % 8
                                if (Mesh(i,j)== Value_gas & rand()<Hydrate_bound_48)
                                    Num_bound_hydrate=Num_bound_hydrate+1;
                                    Mesh(i,j)=Value_bound;
                                    Record_bound_hydrate(Num_bound_hydrate,1)=i;
                                    Record_bound_hydrate(Num_bound_hydrate,2)=j;
                                end
                            end
                        end
                  end
            end
  end
  
  %% 自由水生成
  % 提取颗粒周边2层的区域
 
%   AA_soil=0;
%   AA_qiao=0;
%   AA_bound=0;
%  for i=1:Mesh_x
%      for j=1:Mesh_y
%          if Mesh(i,j)== Value_soil
%              AA_soil=AA_soil+1;
%          end
%          if Mesh(i,j)== Value_qiao
%              AA_qiao=AA_qiao+1;
%          end
%          if Mesh(i,j)== Value_bound
%              AA_bound=AA_bound+1;
%          end
%      end
%  end
Temperature_free_low=0.4*Tmax; % 确定低温区域的下限
Total_free_hydrate=0;

    for i=1:size(Mesh,1)
        for j=1:size(Mesh,2)
            if T_mesh(i,j) < Temperature_free_low
               Total_free_hydrate=Total_free_hydrate+1;
               Recod_free_hydrate(Total_free_hydrate,1)=i;
               Recod_free_hydrate(Total_free_hydrate,2)=j;
            end
        end
    end
 % 打乱编码顺序   
  rowrank=randperm(size(Recod_free_hydrate,1));
  Linshi=Recod_free_hydrate(rowrank,:);
  Recod_free_hydrate=Linshi;  
  
 
  
  Need_free_hydrate=(Mesh_x*Mesh_x-Num_soil)* Content_free_hydrate;
  Num_free_hydrate=0;
  if Need_free_hydrate <= Total_free_hydrate
     while Num_free_hydrate<Need_free_hydrate
        Num_free_hydrate=Num_free_hydrate+1;
        Mesh(Recod_free_hydrate(Num_free_hydrate,1),Recod_free_hydrate(Num_free_hydrate,2))=Value_free;
     end
  else
      msgbox('自由水全部填充都不够，检查参数');
  end
  
%% 大颗粒水合物生成

Need_big_hydrate=(Mesh_x*Mesh_x-Num_soil)*Content_big_hydrate;

% 打乱检索顺序
Num=1;
for i=1:Mesh_x
    for j=1:Mesh_y
        if Mesh(i,j) ~= Value_soil
          Total_order_2(Num,1)=i;
          Total_order_2(Num,2)=j;
          Num=Num+1;
        end

    end    
end

% 打乱总体矩阵
rowrank=randperm(size(Total_order_2,1));
Total_rand_2=Total_order_2(rowrank,:);

% 创建土颗粒核心
Num_big_hydrate=0;



for i=1:size(Total_rand_2,1)
    if rand()< Hydrate_big_core
        Num_big_hydrate= Num_big_hydrate+1;
%         if Mesh(Total_rand_2(i,1),Total_rand_2(i,2)) == Value_soil
%         else
            Mesh(Total_rand_2(i,1),Total_rand_2(i,2))=Value_big;
            Record_big_hydrate(Num_big_hydrate,1)=Total_rand_2(i,1);
            Record_big_hydrate(Num_big_hydrate,2)=Total_rand_2(i,2);
%        end
    end
end


while Num_big_hydrate<Need_big_hydrate
  for index_solid=1:Num_big_hydrate
        index_i= Record_big_hydrate(index_solid,1);
        index_j= Record_big_hydrate(index_solid,2);
 % 固相内核向上边生长, 图1 中右1 方向
        if  Num_big_hydrate < Need_big_hydrate
            if index_j < Mesh_y
                i= index_i; j = index_j + 1; % right 1
                if (Mesh(i,j) ==Value_big & rand() < Hydrate_big_15)
                    Num_big_hydrate=Num_big_hydrate+1;
                    Mesh(i,j)=Value_big;
                   Record_big_hydrate(Num_big_hydrate,1)=i;
                   Record_big_hydrate(Num_big_hydrate,2)=j;
                end
            end
        end
        % 固相内核向上边生长, 图1 中右2 方向
        if  Num_big_hydrate<Need_big_hydrate
            if index_i>1
                i= index_i-1; j = index_j ; %  1
                if (Mesh(i,j)==Value_big & rand()< Hydrate_big_26)
                    Num_big_hydrate=Num_big_hydrate+1;
                    Mesh(i,j)=Value_big;
                   Record_big_hydrate(Num_big_hydrate,1)=i;
                   Record_big_hydrate(Num_big_hydrate,2)=j;
                end
            end
        end
        % 固相内核向左边生长, 图1 中右3 方向
        if  Num_big_hydrate<Need_big_hydrate
            if index_j>1
                i= index_i; j = index_j - 1; % 3
                if (Mesh(i,j)==Value_big & rand()<Hydrate_big_37)
                    Num_big_hydrate=Num_big_hydrate+1;
                    Mesh(i,j)=Value_big;
                    Record_big_hydrate(Num_big_hydrate,1)=i;
                    Record_big_hydrate(Num_big_hydrate,2)=j;
                end
            end
        end
        % 固相内核向下边生长, 图1 中右4 方向
        if  Num_big_hydrate<Need_big_hydrate
            if index_i< Mesh_x
                i= index_i+1; j = index_j; % 4
                if (Mesh(i,j)==Value_big & rand()<Hydrate_big_48)
                    Num_big_hydrate=Num_big_hydrate+1;
                    Mesh(i,j)=Value_big;
                    Record_big_hydrate(Num_big_hydrate,1)=i;
                    Record_big_hydrate(Num_big_hydrate,2)=j;
                end
            end
        end
        % 固相内核向右上边生长, 图1 中右5 方向
        if  Num_big_hydrate<Need_big_hydrate
            if index_i>1 & index_j<Mesh_y
                i= index_i-1; j = index_j + 1; % 5
                if (Mesh(i,j)==Value_big & rand()<Hydrate_big_15)
                    Num_big_hydrate=Num_big_hydrate+1;
                    Mesh(i,j)=Value_big;
                   Record_big_hydrate(Num_big_hydrate,1)=i;
                   Record_big_hydrate(Num_big_hydrate,2)=j;
                end
            end
        end
        % 固相内核向左上边生长, 图1 中右6 方向
        if  Num_big_hydrate<Need_big_hydrate
            if index_i>1 & index_j>1
                i= index_i-1; j = index_j - 1; % 6
                if (Mesh(i,j)==Value_big & rand()<Hydrate_big_26)
                    Num_big_hydrate=Num_big_hydrate+1;
                    Mesh(i,j)=Value_big;
                    Record_big_hydrate(Num_big_hydrate,1)=i;
                    Record_big_hydrate(Num_big_hydrate,2)=j;
                end
            end
        end
        % 固相内核向左下边生长, 图1 中右7 方向
        if  Num_big_hydrate<Need_big_hydrate
            if index_i<Mesh_x & index_j>1
                i= index_i+1; j = index_j - 1; % 7
                if (Mesh(i,j)==Value_big & rand()<Hydrate_big_37)
                    Num_big_hydrate=Num_big_hydrate+1;
                    Mesh(i,j)=Value_big;
                    Record_big_hydrate(Num_big_hydrate,1)=i;
                    Record_big_hydrate(Num_big_hydrate,2)=j;
                end
            end
        end
        % 固相内核向右下边生长, 图1 中右8 方向
        if  Num_big_hydrate<Need_big_hydrate
            if index_i<Mesh_x & index_j<Mesh_y
                i= index_i+1; j = index_j + 1; % 8
                if (Mesh(i,j)==Value_big & rand()<Hydrate_big_48)
                    Num_big_hydrate=Num_big_hydrate+1;
                    Mesh(i,j)=Value_big;
                    Record_big_hydrate(Num_big_hydrate,1)=i;
                    Record_big_hydrate(Num_big_hydrate,2)=j;
                end
            end
        end
  end
end


% figure(1)
% colormap(jet)
% pcolor(T_mesh)

figure(2)
colormap(jet)
pcolor(Mesh)
colorbar















% colormap(jet)
% figure(2)
% pcolor(Mesh)

