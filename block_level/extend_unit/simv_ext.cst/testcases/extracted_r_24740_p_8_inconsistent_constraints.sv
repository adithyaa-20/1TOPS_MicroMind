class c_24740_8;
    rand bit[2:0] imm_src; // rand_mode = ON 

    constraint c_valid_imm_src_this    // (constraint_mode = ON) (extend_unit_seq_item.sv:35)
    {
       (imm_src inside {3'h0, 3'h1, 3'h2, 3'h3, 3'h4, 3'h5, 3'h6});
    }
    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (extend_unit_sequences.sv:342)
    {
       (imm_src == 3'h7);
    }
endclass

program p_24740_8;
    c_24740_8 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00x00z11x0xx1111z10x0z1zx10z1z11xxzxxzxzzxzxxzzzxxzzxzxzzxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
