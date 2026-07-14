class c_244_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_244_6;
    c_244_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxxzxx010xx10x1x11zzzz1101z0zx10xxzxzzzzzxzzzzzzxzzzzxxxxxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
