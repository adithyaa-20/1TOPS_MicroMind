class c_21_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_21_5;
    c_21_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11xxzx1xz110zz0zzxzx101x1x0zzxxxzxxxxxzzxxxxzxxxxzxzzzzzzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
