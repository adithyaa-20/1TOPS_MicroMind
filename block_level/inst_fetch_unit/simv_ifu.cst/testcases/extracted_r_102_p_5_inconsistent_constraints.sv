class c_102_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_102_5;
    c_102_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x001zxzx111x0x1x11zz1101x1x0zxxzxzxxxxxzzzxxxxxzxzxxxxxxxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
