class c_373_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_373_5;
    c_373_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z000xzzx1zxz0z1z1x0x0zxz01001zzzxzxzzzxxxxxzzzxxzxzzzzxzzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
