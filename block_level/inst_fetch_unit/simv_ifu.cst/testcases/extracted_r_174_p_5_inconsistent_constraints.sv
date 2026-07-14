class c_174_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_174_5;
    c_174_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zx1zxx0x11z101z0x1x1z1001zzxz10zxzxzxxxzxxzzxxxxzzzxzzxxxxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
