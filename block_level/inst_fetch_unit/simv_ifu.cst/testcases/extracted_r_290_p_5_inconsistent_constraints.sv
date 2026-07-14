class c_290_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_290_5;
    c_290_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz1xz1x1z0xz01x100110x00xxxx11zxzzzxxzzxxzzzzxzzzzzxzxzzzzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
