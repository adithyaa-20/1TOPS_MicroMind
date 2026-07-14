class c_225_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_225_5;
    c_225_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzz00xx1z1xx0zxx1xz0x010xxx1xx1zxzzzzzxzxzxxzzxzzzzzzxxzxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
