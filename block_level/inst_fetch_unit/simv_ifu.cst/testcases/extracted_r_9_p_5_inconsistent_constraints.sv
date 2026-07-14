class c_9_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_9_5;
    c_9_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xz101zzz111zzz1xz0z0xx0zx0x0xxzzzzzzxxxxzzxzxxzxxxxxxzxzzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
