class c_149_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_149_5;
    c_149_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx110z0zx1z0x01xzz110x0x1zzx11z0zxzxxzxxzzzxxzxxxxxxxxxzxzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
