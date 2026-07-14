class c_138_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_138_5;
    c_138_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz11xxzx1xxz1xz0zz11xzzz1010xx1zzxxzxzxzxxzzzxxzzxxzxxxxxzxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
