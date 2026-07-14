class c_401_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_401_5;
    c_401_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x010zz0z0xzzzxxzxxx0z1xxxxzxz0zxzzxzzzzzxxzxzxzzzxxxzzxxzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
