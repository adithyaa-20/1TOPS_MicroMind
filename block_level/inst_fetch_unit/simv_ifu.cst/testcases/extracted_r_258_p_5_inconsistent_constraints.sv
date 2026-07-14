class c_258_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_258_5;
    c_258_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0010101zzxx11z1100zzzxzz0xz1x0z1zzzzzzzxzzzxzzxzzxxxxxxzzxxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
