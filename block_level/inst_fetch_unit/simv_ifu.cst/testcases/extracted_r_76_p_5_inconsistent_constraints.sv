class c_76_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_76_5;
    c_76_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0xxx011x10xx1x11z0zxzx11z101x1zzxxxzzxxxzzxzxxxzzxxzzxxxxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
