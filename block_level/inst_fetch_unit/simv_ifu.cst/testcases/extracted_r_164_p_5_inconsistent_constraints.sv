class c_164_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_164_5;
    c_164_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxz000xz100z101xzzxzxxx0x11x00xzxzzxxzzzxzzxxxzxzxzxzxzxxxzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
