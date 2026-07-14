class c_128_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_128_5;
    c_128_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x000z101zxx1x01x10xx100101100x0xxzxzzxzzzzxxxzxzzxxzzxzzxxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
