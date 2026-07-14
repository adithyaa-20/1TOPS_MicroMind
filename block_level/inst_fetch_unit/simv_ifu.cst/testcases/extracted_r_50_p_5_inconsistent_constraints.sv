class c_50_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_50_5;
    c_50_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zx1x1z1xxz000111x10xx01zz1zzx1xzzzxxxzxzzzzxxzzxzzxzxzxzxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
