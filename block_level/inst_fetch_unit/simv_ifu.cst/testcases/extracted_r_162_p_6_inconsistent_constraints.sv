class c_162_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_162_6;
    c_162_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1zx1zz100x1zzxzzxxz01101zxzx0zxxxzzxzxxzzxxxzxzxzxzxzzzxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
