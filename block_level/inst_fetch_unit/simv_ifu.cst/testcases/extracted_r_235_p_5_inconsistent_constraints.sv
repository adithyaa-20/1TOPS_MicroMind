class c_235_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_235_5;
    c_235_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zxxz1x0x10110x101x011x1zxz010xzzzxzxzxzzxxzzxzxxxzzzzzxxzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
