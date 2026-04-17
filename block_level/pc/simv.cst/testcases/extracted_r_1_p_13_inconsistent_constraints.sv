class c_1_13;
    rand bit[0:0] rst_in; // rand_mode = ON 

    constraint default_idle_c_this    // (constraint_mode = ON) (pc_seq_item.sv:64)
    {
       (rst_in == 1'h0);
    }
    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (pc_sequences.sv:68)
    {
       (rst_in == 1'h1);
    }
endclass

program p_1_13;
    c_1_13 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zzzz110zx1101001xxx0001000110xxzxxzxxzxxxxxxxzxxxzzzzxxxzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
