class c_122_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_122_6;
    c_122_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zzz0010xxxzz1z1x1x1x1xxz0xx1xx1zxxxxxzxxxxxxxxxxxzzxzzzzxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
