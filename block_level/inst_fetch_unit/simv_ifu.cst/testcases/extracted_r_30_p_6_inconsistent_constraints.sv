class c_30_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_30_6;
    c_30_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zzxz0xxz100xx11x1xz0xz1x1z100xxxxxzzzxzxxzzxzzzzzzzxzxzxxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
