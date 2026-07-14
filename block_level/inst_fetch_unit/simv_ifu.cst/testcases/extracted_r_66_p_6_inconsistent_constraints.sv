class c_66_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_66_6;
    c_66_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z1zz01zx00011xxzz1x1x0x0z0110zzzxxzzxxxzxxxzzxxzzxzxzzxzxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
