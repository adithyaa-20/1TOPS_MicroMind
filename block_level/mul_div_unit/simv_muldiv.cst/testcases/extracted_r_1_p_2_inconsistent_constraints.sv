class c_1_2;
    rand bit[0:0] rst; // rand_mode = ON 

    constraint c_rst_default_this    // (constraint_mode = ON) (MulDivUnit_seq_item.sv:44)
    {
       (rst == 1'h0);
    }
    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (MulDivUnit_seq.sv:37)
    {
       (rst == 1'h1);
    }
endclass

program p_1_2;
    c_1_2 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x101zzzxx111zzz0zxx0zzzxxz10xzzzzzxxzxxzzxzxxzxzxxzxzxxxzxzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
