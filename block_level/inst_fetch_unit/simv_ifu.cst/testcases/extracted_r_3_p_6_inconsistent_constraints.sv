class c_3_6;
    bit[0:0] hold_arready_low = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:88)
    {
       (hold_arready_low == 1'h1);
    }
endclass

program p_3_6;
    c_3_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011011x010zxzx0xx0z10z0zxz11z0z0xzzzxzzxxxzzxxzxxxxxxxzzzxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
