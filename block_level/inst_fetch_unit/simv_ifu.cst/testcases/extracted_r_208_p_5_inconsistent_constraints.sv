class c_208_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_208_5;
    c_208_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx10xxzxzx1xx1xzxzxxz0x0z00x11z1zzxxxzzxxxzxxxxxzxxxxzxzzxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
