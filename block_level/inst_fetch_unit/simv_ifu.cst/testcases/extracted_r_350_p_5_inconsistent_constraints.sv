class c_350_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_350_5;
    c_350_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1010zxz1z1zz00z0x11011x0xxxzzxxzxxzzxzzzxxzxxzzxxxxxzzxzzxxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
