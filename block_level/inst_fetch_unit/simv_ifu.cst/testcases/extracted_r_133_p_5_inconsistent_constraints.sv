class c_133_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_133_5;
    c_133_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00zzz0z0xzx0x00xxz01101xzzx1z1xzzzzzzzzxxzzxzzzxxxxzxzzxzzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
