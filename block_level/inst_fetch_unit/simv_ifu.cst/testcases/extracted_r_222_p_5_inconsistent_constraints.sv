class c_222_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_222_5;
    c_222_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z010z101x1xxx0x0x1zxzzzz0xx1xxzxzzzxxxxzxzzxzxxxxxxzxzxxzzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
