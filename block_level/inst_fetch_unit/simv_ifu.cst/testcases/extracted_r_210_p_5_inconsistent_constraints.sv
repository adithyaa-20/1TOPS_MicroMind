class c_210_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_210_5;
    c_210_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x11xx1zzz1z0xzxx01z1z1zx01110zzzzxxzzxzzzzxzxxxxxxxxzzzxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
