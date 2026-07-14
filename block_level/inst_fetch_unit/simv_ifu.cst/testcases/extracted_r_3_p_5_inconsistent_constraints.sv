class c_3_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_3_5;
    c_3_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00010z1zz0xx101xxxxz1zxxzxzz1z0zxxxxxzxzxzxxxzxzxzzxxzzxxzxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
