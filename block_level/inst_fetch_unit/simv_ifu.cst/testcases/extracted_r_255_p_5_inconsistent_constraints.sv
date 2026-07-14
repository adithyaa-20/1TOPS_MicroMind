class c_255_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_255_5;
    c_255_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxzzx1z1xxxxxzxzz011101x00zzz10xzxxzzzzzxzzxzxxxxzzxzzxzzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
