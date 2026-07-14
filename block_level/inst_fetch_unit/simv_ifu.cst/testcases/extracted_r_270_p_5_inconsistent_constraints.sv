class c_270_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_270_5;
    c_270_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1x0z0zxzx0xx0zzxx0010xz1z00zxxzzzxxxxzxxzxzzzzxxxzxzzzxxzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
