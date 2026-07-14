class c_242_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_242_6;
    c_242_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx00z110z0z0zx1zx0zzxx1z1xxz10zzzzxxzxxxxzxzzzzxzxxzzzxxxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
