class c_234_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_234_6;
    c_234_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01zz0xzx1z1x0zzz0100011z101z0z00zxzxzxzzxxzxzxzzzxzxzzzxxzzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
