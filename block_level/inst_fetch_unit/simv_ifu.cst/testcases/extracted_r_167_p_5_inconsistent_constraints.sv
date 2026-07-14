class c_167_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_167_5;
    c_167_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xz1z1z0zz1zz00x1xxz11x11z0z0xz1zzzxxxxzxxzzzxzxxzzzxxxzzzxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
