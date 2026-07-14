class c_426_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_426_5;
    c_426_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzzz1zx0xx1xzx0zzxx10zxzzx0z10zzzzxzxxzxzxzxzxxxzxxzzxzzxxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
