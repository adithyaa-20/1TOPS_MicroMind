class c_24_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_24_6;
    c_24_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxzxxx0x1xxzx001z1xxz0x0x100zx01zxzzxxxzzzzzxxzzxxxxxxxzzxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
