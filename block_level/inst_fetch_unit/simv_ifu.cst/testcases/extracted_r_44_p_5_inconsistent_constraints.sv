class c_44_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_44_5;
    c_44_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xx11zx1x1x00011zx110z1010z1x10xzxzzzzzxxzxxxzxzxzxxxxzxzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
