class c_73_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_73_5;
    c_73_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00x00z1xxx01zz0xxxx0zxz01zx1z1zzxxzxzzzzxzxxxzxxxzzzzzxzzzzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
