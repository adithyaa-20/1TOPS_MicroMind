class c_188_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_188_5;
    c_188_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx110zz1zx0zxx01101x1x1001z11xzzzxxzzxzzzzzxzxxxzzzxxxzzzxzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
