class c_145_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_145_5;
    c_145_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zxx00zxx00z0z11110z1x10z00xxz0zzzxxzzzxxxzxzzxxzzxxxzxzxxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
