class c_120_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_120_6;
    c_120_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x0110zx00z0z1zzz0z0zz010zx010zxzxzxzzxxxxzzxxxxzzzxzzxzzzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
