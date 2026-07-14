class c_3_3;
    bit[31:0] a = 32'hffffff9c;
    rand bit[31:0] rd_1; // rand_mode = ON 

    constraint c_rd1_corners_this    // (constraint_mode = ON) (MulDivUnit_seq_item.sv:47)
    {
       (rd_1 dist {32'h0 :/ 5, 32'h1 :/ 5, 32'hffffffff :/ 5, 32'h80000000 :/ 5, 32'h7fffffff :/ 5, [32'h2:32'h7ffefffe] :/ 40, [32'h80000001:32'hfffefffe] :/ 35});
    }
    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (MulDivUnit_seq.sv:60)
    {
       (rd_1 == a);
    }
endclass

program p_3_3;
    c_3_3 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xz11x11xz1z1z1xxzx100x110zzxx00xzzxxxxzxzxzxzxzxxzxzxxxxxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
