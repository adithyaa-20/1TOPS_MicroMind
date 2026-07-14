class c_386_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_386_5;
    c_386_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01xzx1x11xx110010x0010010zz1010zxzzzxxzxxzzxzzxzzzxzzxzzzxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
