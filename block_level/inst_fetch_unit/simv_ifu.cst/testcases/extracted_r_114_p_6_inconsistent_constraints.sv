class c_114_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_114_6;
    c_114_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x011xxxx001xx1x10x1x00z11xx0zxxxzzxxxxxxxxxxxzzzzzxzzzxzxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
