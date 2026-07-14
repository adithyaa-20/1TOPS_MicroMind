class c_12_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_12_6;
    c_12_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxxzzzz011z0xzxxzx0xzzzx1xx0zz10zzxxzxxxzxzxzxxzzzzzxxxxxxzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
