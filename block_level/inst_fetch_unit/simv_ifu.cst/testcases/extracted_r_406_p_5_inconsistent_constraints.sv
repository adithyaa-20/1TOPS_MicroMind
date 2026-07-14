class c_406_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_406_5;
    c_406_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx1z1x00xxzxzxx101xz00x11xx01zxxxzxzxxzxxxxxzzzxzxzxxxzzzzxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
