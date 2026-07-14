class c_194_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_194_5;
    c_194_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x011zz001zx10x0110z1zz00000z101zxxzzxxzzzxxxzzxxzzzzxzzzxxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
