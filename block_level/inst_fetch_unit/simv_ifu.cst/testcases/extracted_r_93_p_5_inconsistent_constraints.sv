class c_93_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_93_5;
    c_93_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z1101111xxz1xxx0zxz011xzxzxzz0xzzzzzzzxzxxxzzzzzxzxzxxzzzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
